import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event.dart';
import '../models/reservation.dart';

/// Povprečna ocena prodajalca in besedilo za prikaz.
class RatingSummary {
  const RatingSummary({required this.count, required this.average});
  final int count;
  final double average;

  String get label => count == 0 ? 'Še ni ocen' : '★ ${average.toStringAsFixed(1)} ($countLabel)';

  /// Pravilna oblika besede "ocena": 1 ocena, 2 oceni, 3 ocene, 5 ocen.
  String get countLabel {
    final d = count % 10;
    final t = count % 100;
    if (t != 11 && d == 1) return '$count ocena';
    if (t != 12 && d == 2) return '$count oceni';
    if ((t < 10 || t > 19) && (d == 3 || d == 4)) return '$count ocene';
    return '$count ocen';
  }
}

class ReservationService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _reservations => _db.collection('reservations');
  CollectionReference<Map<String, dynamic>> get _ratings => _db.collection('ratings');
  DocumentReference<Map<String, dynamic>> _event(String id) => _db.collection('events').doc(id);

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;
  String? get _email => FirebaseAuth.instance.currentUser?.email;

  List<Reservation> _sorted(QuerySnapshot<Map<String, dynamic>> s) {
    final list = s.docs.map(Reservation.fromDoc).toList();
    list.sort((a, b) => (b.createdAt ?? DateTime(2000)).compareTo(a.createdAt ?? DateTime(2000)));
    return list;
  }

  // ---------- branje ----------

  /// Moji nakupi (kot kupec), najnovejši najprej.
  Stream<List<Reservation>> watchMyPurchases() {
    final uid = _uid;
    if (uid == null) return Stream<List<Reservation>>.value(<Reservation>[]);
    return _reservations.where('buyerId', isEqualTo: uid).snapshots().map(_sorted);
  }

  /// Moje prodaje (kot prodajalec), najnovejši najprej.
  Stream<List<Reservation>> watchMySales() {
    final uid = _uid;
    if (uid == null) return Stream<List<Reservation>>.value(<Reservation>[]);
    return _reservations.where('sellerId', isEqualTo: uid).snapshots().map(_sorted);
  }

  /// Aktivna ali zaključena rezervacija trenutnega kupca za ta dogodek. Null, če je ni.
  Stream<Reservation?> watchMyReservationFor(String eventId) {
    final uid = _uid;
    if (uid == null) return Stream<Reservation?>.value(null);
    return _reservations
        .where('eventId', isEqualTo: eventId)
        .where('buyerId', isEqualTo: uid)
        .snapshots()
        .map<Reservation?>((s) {
      final relevant = s.docs
          .map(Reservation.fromDoc)
          .where((r) => r.status != resRejected && r.status != resCancelled)
          .toList();
      return relevant.isEmpty ? null : relevant.first;
    });
  }

  /// ID-ji rezervacij, za katere je trenutni uporabnik že oddal oceno.
  Stream<Set<String>> watchMyRatedIds() {
    final uid = _uid;
    if (uid == null) return Stream<Set<String>>.value(<String>{});
    return _ratings
        .where('buyerId', isEqualTo: uid)
        .snapshots()
        .map((s) => s.docs.map((d) => d.id).toSet());
  }

  /// Povprečje in število ocen prodajalca v živo.
  Stream<RatingSummary> watchSellerRating(String sellerId) =>
      _ratings.where('sellerId', isEqualTo: sellerId).snapshots().map((s) {
        final count = s.docs.length;
        if (count == 0) return const RatingSummary(count: 0, average: 0);
        final sum = s.docs.fold<num>(0, (acc, d) => acc + ((d.data()['stars'] as num?) ?? 0));
        return RatingSummary(count: count, average: sum / count);
      });

  // ---------- dejanja kupca ----------

  /// Kupec pošlje zahtevo: ponujena cena, kraj srečanja in kratko sporočilo prodajalcu.
  Future<void> requestPurchase(
    EventItem e, {
    required int offerPrice,
    required String meetingPlace,
    String message = '',
  }) async {
    final uid = _uid;
    if (uid == null) throw StateError('Nisi prijavljen.');
    if (e.ownerId == uid) throw StateError('Svoje vstopnice ne moreš kupiti.');
    if (!e.available) throw StateError('Vstopnica ni več na voljo.');
    if (offerPrice < 0) throw StateError('Cena ne sme biti negativna.');
    if (meetingPlace.trim().isEmpty) throw StateError('Vpiši, kje se dobita.');
    if (meetingPlace.trim().length > 120) {
      throw StateError('Kraj srečanja sme imeti največ 120 znakov.');
    }
    if (message.trim().length > 300) {
      throw StateError('Sporočilo sme imeti največ 300 znakov.');
    }

    final mine = await _reservations
        .where('eventId', isEqualTo: e.id)
        .where('buyerId', isEqualTo: uid)
        .get();
    final open = mine.docs.any((d) {
      final st = d.data()['status'];
      return st == resRequested || st == resConfirmed;
    });
    if (open) throw StateError('Zahteva za to vstopnico je že poslana.');

    await _reservations.add({
      'eventId': e.id,
      'eventTitle': e.title,
      'sellerId': e.ownerId,
      'sellerEmail': e.ownerEmail,
      'buyerId': uid,
      'buyerEmail': _email ?? '',
      'price': e.price,
      'offerPrice': offerPrice,
      'meetingPlace': meetingPlace.trim(),
      'message': message.trim(),
      'status': resRequested,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Prekliče zahtevo ali potrjeno rezervacijo. Lahko jo prekliče kupec ali prodajalec.
  Future<void> cancel(Reservation r) async {
    if (!r.isOpen) throw StateError('Te rezervacije ni več mogoče preklicati.');
    final batch = _db.batch();
    batch.update(_reservations.doc(r.id), {
      'status': resCancelled,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (r.status == resConfirmed) {
      // Vstopnica se spet objavi kot na voljo.
      batch.update(_event(r.eventId), {'status': statusAvailable, 'reservedBy': ''});
    }
    await batch.commit();
  }

  /// Kupec potrdi, da je vstopnico prejel. Vstopnica postane prodana.
  Future<void> complete(Reservation r) async {
    if (r.status != resConfirmed) {
      throw StateError('Prejem lahko potrdiš samo pri potrjeni rezervaciji.');
    }
    final batch = _db.batch();
    batch.update(_reservations.doc(r.id), {
      'status': resCompleted,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_event(r.eventId), {'status': statusSold});
    await batch.commit();
  }

  // ---------- dejanja prodajalca ----------

  /// Prodajalec potrdi zahtevo. Vstopnica postane rezervirana za tega kupca.
  Future<void> confirm(Reservation r) async {
    if (r.status != resRequested) throw StateError('Zahteva ni več čakajoča.');
    final ev = await _event(r.eventId).get();
    if (!ev.exists) throw StateError('Vstopnica ne obstaja več.');
    if (!EventItem.fromDoc(ev).available) {
      throw StateError('Vstopnica je že rezervirana ali prodana.');
    }
    final batch = _db.batch();
    batch.update(_reservations.doc(r.id), {
      'status': resConfirmed,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_event(r.eventId), {'status': statusReserved, 'reservedBy': r.buyerId});
    await batch.commit();
  }

  /// Prodajalec zavrne zahtevo.
  Future<void> reject(Reservation r) async {
    if (r.status != resRequested) throw StateError('Zahteva ni več čakajoča.');
    await _reservations.doc(r.id).update({
      'status': resRejected,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------- ocena ----------

  /// Kupec oceni prodajalca po zaključenem nakupu. Ena ocena na eno rezervacijo.
  Future<void> rateSeller(Reservation r, {required int stars, required String comment}) async {
    final uid = _uid;
    if (uid == null) throw StateError('Nisi prijavljen.');
    if (r.buyerId != uid || r.status != resCompleted) {
      throw StateError('Oceniti je mogoče samo zaključen nakup.');
    }
    if (stars < 1 || stars > 5) throw StateError('Izberi od 1 do 5 zvezdic.');
    if (comment.length > 300) throw StateError('Komentar sme imeti največ 300 znakov.');
    // ID ocene je ID rezervacije, zato se ocena ne da oddati dvakrat.
    final ref = _ratings.doc(r.id);
    await _db.runTransaction<void>((tx) async {
      final existing = await tx.get(ref);
      if (existing.exists) throw StateError('Ta nakup je že ocenjen.');
      tx.set(ref, {
        'reservationId': r.id,
        'eventTitle': r.eventTitle,
        'sellerId': r.sellerId,
        'buyerId': uid,
        'stars': stars,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
