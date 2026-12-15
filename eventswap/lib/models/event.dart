import 'package:cloud_firestore/cloud_firestore.dart';

/// Stanja vstopnice: na voljo -> rezervirano (potrjen kupec) -> prodano.
const statusAvailable = 'available';
const statusReserved = 'reserved';
const statusSold = 'sold';

/// Imena mesecev v slovenščini, indeks 0 = januar.
const _monthNames = [
  'januar', 'februar', 'marec', 'april', 'maj', 'junij',
  'julij', 'avgust', 'september', 'oktober', 'november', 'december',
];

/// Mesec kot število 1-12. Razume tudi stare vnose ("12", "jun", "Junij").
/// Vrne 0, če mesec ni prepoznan.
int monthNumber(String m) {
  final t = m.trim().toLowerCase();
  final n = int.tryParse(t);
  if (n != null) return (n >= 1 && n <= 12) ? n : 0;
  if (t.length < 3) return 0;
  return _monthNames.indexWhere((name) => name.startsWith(t)) + 1;
}

/// Ime meseca za prikaz, npr. "Junij". Neprepoznan vnos vrne nespremenjen.
String monthDisplay(String m) {
  final n = monthNumber(m);
  if (n == 0) return m;
  final name = _monthNames[n - 1];
  return name[0].toUpperCase() + name.substring(1);
}

/// Kratica za značko na sliki, npr. "JUN".
String monthShort(String m) {
  final n = monthNumber(m);
  if (n == 0) return m.toUpperCase();
  return _monthNames[n - 1].substring(0, 3).toUpperCase();
}

/// Sestavi datum iz polj dan, mesec, leto. Vrne null, če datum ne obstaja.
DateTime? parseEventDate(String day, String month, String year) {
  final y = int.tryParse(year.trim());
  final d = int.tryParse(day.trim());
  final m = monthNumber(month);
  if (y == null || d == null || m == 0) return null;
  final date = DateTime(y, m, d);
  // DateTime sam popravi neveljavne datume (31. feb -> 3. mar), zato preverimo, ali se ujemajo.
  if (date.year != y || date.month != m || date.day != d) return null;
  return date;
}

class EventItem {
  EventItem({
    this.id = '',
    this.ownerId = '',
    this.ownerEmail = '',
    required this.day,
    required this.month,
    required this.year,
    required this.time,
    required this.title,
    required this.venue,
    required this.price,
    bool sold = false,
    String? status,
    this.reservedBy = '',
    this.imageUrl = '',
  }) : status = status ?? (sold ? statusSold : statusAvailable);

  final String id;
  final String ownerId;
  final String ownerEmail;
  final String day; // "1".."31"
  final String month; // "1".."12" (stari zapisi so lahko tudi "jun")
  final String year; // "2027"
  final String time; // "19:00"
  final String title;
  final String venue;
  final int price;
  final String status; // available | reserved | sold
  final String reservedBy; // UID kupca s potrjeno rezervacijo ali ""
  final String imageUrl; // data:image/...;base64,... ali ""

  bool get sold => status == statusSold;
  bool get reserved => status == statusReserved;
  bool get available => status == statusAvailable;

  factory EventItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    // Vrednosti beremo kot besedilo, ker je v bazi lahko tudi število (npr. "day": 1).
    String text(String key) => d[key]?.toString() ?? '';
    final rawStatus = text('status');
    return EventItem(
      id: doc.id,
      ownerId: text('ownerId'),
      ownerEmail: text('ownerEmail'),
      day: text('day'),
      month: text('month'),
      year: text('year'),
      time: text('time'),
      title: text('title'),
      venue: text('venue'),
      price: (num.tryParse(text('price')) ?? 0).toInt(),
      sold: d['sold'] == true, // stari zapisi brez polja status
      status: rawStatus.isEmpty ? null : rawStatus,
      reservedBy: text('reservedBy'),
      imageUrl: text('imageUrl'),
    );
  }

  /// Polja, ki jih lastnik lahko spremeni. Stanje (status) in rezervacija se tu namenoma ne spreminjata.
  Map<String, dynamic> editableMap() => {
        'day': day,
        'month': month,
        'year': year,
        'time': time,
        'title': title,
        'venue': venue,
        'price': price,
        'imageUrl': imageUrl,
      };

  String get sellerName => ownerEmail.isEmpty ? 'Neznan prodajalec' : ownerEmail.split('@').first;

  /// Ureja in briše lahko samo lastnik objave ali admin.
  bool canManage({required String? uid, required bool isAdmin}) =>
      isAdmin || (uid != null && uid.isNotEmpty && ownerId == uid);

  /// query mora biti že v malih črkah
  bool matches(String query) =>
      query.isEmpty || title.toLowerCase().contains(query) || venue.toLowerCase().contains(query);
}
