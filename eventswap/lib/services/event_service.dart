import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event.dart';

class EventService {
  final _events = FirebaseFirestore.instance.collection('events');
  final _users = FirebaseFirestore.instance.collection('users');

  String? get currentUid => FirebaseAuth.instance.currentUser?.uid;
  String? get currentEmail => FirebaseAuth.instance.currentUser?.email;

  List<EventItem> _mapList(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map(EventItem.fromDoc).toList();

  /// Vsi dogodki, za domačo stran.
  Stream<List<EventItem>> watchEvents() => _events.snapshots().map(_mapList);

  /// Samo dogodki, ki jih je objavil trenutni uporabnik.
  Stream<List<EventItem>> watchMyEvents() {
    final uid = currentUid;
    if (uid == null) return Stream.value(<EventItem>[]);
    return _events.where('ownerId', isEqualTo: uid).snapshots().map(_mapList);
  }

  /// En dogodek v živo. Vrne null, če dokument ne obstaja (npr. je bil izbrisan).
  Stream<EventItem?> watchEvent(String id) =>
      _events.doc(id).snapshots().map((d) => d.exists ? EventItem.fromDoc(d) : null);

  Future<bool> isAdmin() async {
    final uid = currentUid;
    if (uid == null) return false;
    final doc = await _users.doc(uid).get();
    return doc.data()?['role'] == 'admin';
  }

  /// Nova objava. Lastnik, stanje "available" in čas objave se zapišejo tukaj.
  Future<void> create(EventItem e) async {
    final uid = currentUid;
    if (uid == null) throw StateError('Nisi prijavljen.');
    await _events.add({
      ...e.editableMap(),
      'ownerId': uid,
      'ownerEmail': currentEmail ?? '',
      'status': statusAvailable,
      'reservedBy': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update(String id, EventItem e) => _events.doc(id).update(e.editableMap());

  Future<void> delete(String id) => _events.doc(id).delete();
}
