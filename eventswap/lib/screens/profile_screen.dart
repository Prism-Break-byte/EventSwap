import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../models/event.dart';
import '../models/reservation.dart';
import '../services/auth_service.dart';
import '../services/event_service.dart';
import '../services/reservation_service.dart';
import '../theme.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/event_card.dart';
import 'details_screen.dart';
import 'event_form_screen.dart';
import 'trades_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _service = EventService();
  final _reservations = ReservationService();
  late final String _uid = FirebaseAuth.instance.currentUser?.uid ?? '';
  late final Stream<AppUser?> _userStream = _uid.isEmpty
      ? Stream<AppUser?>.value(null)
      : FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .snapshots()
          .map((d) => d.exists ? AppUser.fromDoc(d) : _fallbackUser());
  late final Stream<RatingSummary> _ratingStream = _reservations.watchSellerRating(_uid);
  late final Stream<List<Reservation>> _purchasesStream = _reservations.watchMyPurchases();
  late final Stream<List<EventItem>> _myEventsStream = _service.watchMyEvents();

  /// Če profil v zbirki users še ne obstaja, prikažemo podatke iz prijave.
  AppUser _fallbackUser() {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    return AppUser(
      uid: _uid,
      email: email,
      nickname: email.contains('@') ? email.split('@').first : 'uporabnik',
    );
  }

  void _signOut() {
    // Zapremo vse odprte strani, sicer profil ostane odprt tudi po odjavi.
    Navigator.of(context).popUntil((route) => route.isFirst);
    AuthService().signOut();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        bottomNavigationBar: AppBottomBar(
          active: AppTab.profile,
          onHome: () => Navigator.of(context).pop(),
          onPublish: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const EventFormScreen()),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: StreamBuilder<AppUser?>(
              stream: _userStream,
              builder: (context, userSnap) {
                if (userSnap.hasError) return Center(child: Text('Napaka pri branju profila: ${userSnap.error}'));
                if (userSnap.connectionState == ConnectionState.waiting && !userSnap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final user = userSnap.data;
                if (user == null) {
                  return Center(child: Text('Profila ni mogoče naložiti.', style: manrope(size: 15, color: AppColors.muted)));
                }
                return StreamBuilder<RatingSummary>(
                  stream: _ratingStream,
                  builder: (context, ratingSnap) {
                    final rating = ratingSnap.data ?? const RatingSummary(count: 0, average: 0);
                    return StreamBuilder<List<Reservation>>(
                      stream: _purchasesStream,
                      builder: (context, purSnap) {
                        final completed = (purSnap.data ?? const <Reservation>[])
                            .where((r) => r.status == resCompleted)
                            .length;
                        return StreamBuilder<List<EventItem>>(
                          stream: _myEventsStream,
                          builder: (context, evSnap) {
                            final events = evSnap.data ?? const <EventItem>[];
                            return _content(context, user, rating, completed, events);
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ),
      );

  Widget _content(
    BuildContext context,
    AppUser user,
    RatingSummary rating,
    int purchases,
    List<EventItem> events,
  ) {
    final available = events.where((e) => e.available).length;
    final sold = events.where((e) => e.sold).length;

    return ListView(
      padding: const EdgeInsets.only(top: 20, bottom: 24),
      children: [
        Row(
          children: [
            Text('Moj profil', style: manrope(size: 22, weight: FontWeight.w800, letterSpacing: -0.4)),
            const Spacer(),
            IconButton(
              tooltip: 'Odjava',
              icon: const Icon(Icons.logout, color: AppColors.ink),
              onPressed: _signOut,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(user.nickname, style: manrope(size: 18, weight: FontWeight.w800)),
                  ),
                  _RolePill(admin: user.isAdmin),
                ],
              ),
              const SizedBox(height: 6),
              Text(rating.label, style: manrope(size: 15, weight: FontWeight.w700, color: AppColors.soft)),
              const SizedBox(height: 14),
              Text('E-pošta', style: manrope(size: 13, weight: FontWeight.w600, color: AppColors.muted)),
              Text(user.email, style: manrope(size: 15, weight: FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _Stat(value: available, label: 'Aktivne'),
            _Stat(value: sold, label: 'Prodane'),
            _Stat(value: purchases, label: 'Nakupi'),
          ],
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const TradesScreen()),
          ),
          icon: const Icon(Icons.swap_horiz),
          label: const Text('Moji nakupi in prodaje'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.ink,
            side: const BorderSide(color: AppColors.line),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 24),
        Text('Moji dogodki', style: manrope(size: 20, weight: FontWeight.w800, letterSpacing: -0.3)),
        if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Še nimaš objavljenih vstopnic.',
              textAlign: TextAlign.center,
              style: manrope(size: 15, color: AppColors.muted),
            ),
          ),
        for (final e in events)
          EventCard(
            event: e,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => DetailsScreen(eventId: e.id)),
            ),
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$value', style: manrope(size: 20, weight: FontWeight.w800, color: AppColors.stub)),
              Text(label, style: manrope(size: 13, color: AppColors.muted)),
            ],
          ),
        ),
      );
}

class _RolePill extends StatelessWidget {
  const _RolePill({required this.admin});
  final bool admin;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(999)),
        child: Text(
          admin ? 'Admin' : 'Uporabnik',
          style: manrope(size: 12, weight: FontWeight.w800, color: AppColors.accentText),
        ),
      );
}
