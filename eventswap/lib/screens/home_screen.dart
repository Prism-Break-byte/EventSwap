import 'package:flutter/material.dart';
import '../models/event.dart';
import '../parts.dart';
import '../services/auth_service.dart';
import '../services/event_service.dart';
import '../theme.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/event_actions.dart';
import '../widgets/event_card.dart';
import 'details_screen.dart';
import 'event_form_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = EventService();
  final _search = TextEditingController();
  late final Stream<List<EventItem>> _eventsStream = _service.watchEvents();
  String _query = '';
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _service.isAdmin().then((v) {
      if (mounted) setState(() => _isAdmin = v);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _canManage(EventItem e) => e.canManage(uid: _service.currentUid, isAdmin: _isAdmin);

  void _openForm([EventItem? existing]) => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EventFormScreen(existing: existing)),
      );

  void _openDetails(EventItem e) => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => DetailsScreen(eventId: e.id)),
      );

  void _openProfile() => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );

  void _showActions(EventItem e) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bg,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Uredi'),
              onTap: () {
                Navigator.pop(ctx);
                _openForm(e);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Izbriši'),
              onTap: () {
                Navigator.pop(ctx);
                confirmDeleteEvent(context, e);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        bottomNavigationBar: AppBottomBar(
          active: AppTab.home,
          onProfile: _openProfile,
          onPublish: () => _openForm(),
        ),
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Lockup(size: 32, word: 18),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Odjava',
                      icon: const Icon(Icons.logout, color: AppColors.ink),
                      onPressed: () => AuthService().signOut(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _search,
                        style: manrope(size: 15),
                        onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                        decoration: fieldDecoration(hint: 'Išči dogodek', icon: Icons.search),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text('Na voljo', style: manrope(size: 22, weight: FontWeight.w800, letterSpacing: -0.4)),
                Expanded(
                  child: StreamBuilder<List<EventItem>>(
                    stream: _eventsStream,
                    builder: (context, snap) {
                      if (snap.hasError) {
                        return Center(child: Text('Napaka pri branju: ${snap.error}'));
                      }
                      if (!snap.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final events = snap.data!.where((e) => e.matches(_query)).toList();
                      if (events.isEmpty) {
                        return const Center(child: Text('Ni dogodkov.'));
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: events.length,
                        itemBuilder: (context, i) {
                          final e = events[i];
                          return EventCard(
                            event: e,
                            onTap: () => _openDetails(e),
                            onLongPress: _canManage(e) ? () => _showActions(e) : null,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
