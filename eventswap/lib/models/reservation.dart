import 'package:cloud_firestore/cloud_firestore.dart';

/// Stanja rezervacije (nakupa).
const resRequested = 'requested';
const resConfirmed = 'confirmed';
const resRejected = 'rejected';
const resCancelled = 'cancelled';
const resCompleted = 'completed';

class Reservation {
  const Reservation({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.sellerId,
    required this.sellerEmail,
    required this.buyerId,
    required this.buyerEmail,
    required this.price,
    required this.status,
    this.offerPrice = 0,
    this.meetingPlace = '',
    this.message = '',
    this.createdAt,
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final String sellerId;
  final String sellerEmail;
  final String buyerId;
  final String buyerEmail;
  final int price; // cena vstopnice
  final String status;
  final int offerPrice; // cena, ki jo ponuja kupec
  final String meetingPlace; // kje se dobita
  final String message; // sporočilo prodajalcu
  final DateTime? createdAt;

  factory Reservation.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    String text(String key) => d[key]?.toString() ?? '';
    final price = (num.tryParse(text('price')) ?? 0).toInt();
    return Reservation(
      id: doc.id,
      eventId: text('eventId'),
      eventTitle: text('eventTitle'),
      sellerId: text('sellerId'),
      sellerEmail: text('sellerEmail'),
      buyerId: text('buyerId'),
      buyerEmail: text('buyerEmail'),
      price: price,
      status: text('status'),
      offerPrice: (num.tryParse(text('offerPrice')) ?? price).toInt(),
      meetingPlace: text('meetingPlace'),
      message: text('message'),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Odprta rezervacija: še čaka ali je potrjena.
  bool get isOpen => status == resRequested || status == resConfirmed;

  String get statusLabel {
    switch (status) {
      case resRequested:
        return 'Čaka potrditve';
      case resConfirmed:
        return 'Potrjeno';
      case resRejected:
        return 'Zavrnjeno';
      case resCancelled:
        return 'Preklicano';
      case resCompleted:
        return 'Zaključeno';
      default:
        return status;
    }
  }
}
