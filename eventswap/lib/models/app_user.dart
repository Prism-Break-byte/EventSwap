import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.nickname,
    this.role = 'user',
    this.photoUrl = '',
    this.ratingSum = 0,
    this.ratingCount = 0,
  });

  final String uid;
  final String email;
  final String nickname;
  final String role;
  final String photoUrl;
  final int ratingSum;
  final int ratingCount;

  bool get isAdmin => role.toLowerCase() == 'admin';

  double get ratingAvg =>
      ratingCount == 0 ? 0.0 : (ratingSum / ratingCount);

  String get formattedRating =>
      ratingCount == 0 ? 'Brez ocen' : '${ratingAvg.toStringAsFixed(1)} ($ratingCount ocen)';

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final email = d['email'] as String? ?? '';
    final fallbackNick = email.contains('@') ? email.split('@').first : 'uporabnik';
    return AppUser(
      uid: doc.id,
      email: email,
      nickname: [d['nickname'], d['name']]
          .whereType<String>()
          .map((s) => s.trim())
          .firstWhere((s) => s.isNotEmpty, orElse: () => fallbackNick),
      role: (d['role'] as String?)?.trim().isNotEmpty == true
          ? (d['role'] as String).trim()
          : 'user',
      photoUrl: d['photoUrl'] as String? ?? '',
      ratingSum: (d['ratingSum'] as num? ?? 0).toInt(),
      ratingCount: (d['ratingCount'] as num? ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toMap() => {
        'email': email,
        'nickname': nickname,
        'role': role,
        'photoUrl': photoUrl,
        'ratingSum': ratingSum,
        'ratingCount': ratingCount,
      };
}
