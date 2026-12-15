import 'package:flutter/material.dart';
import '../models/event.dart';
import '../models/reservation.dart';
import '../parts.dart';
import '../services/event_service.dart';
import '../services/reservation_service.dart';
import '../theme.dart';
import '../widgets/event_actions.dart';
import '../widgets/event_image.dart';
import 'event_form_screen.dart';

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.eventId});
  final String eventId;

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final _events = EventService();
  final _reservations = ReservationService();
  late final Stream<EventItem?> _eventStream = _events.watchEvent(widget.eventId);
  late final Stream<Reservation?> _myReservation =
      _reservations.watchMyReservationFor(widget.eventId);
  bool _isAdmin = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _events.isAdmin().then((v) {
      if (mounted) setState(() => _isAdmin = v);
    });
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _dialogField(String label, TextEditingController c,
      {String? hint, TextInputType? keyboard, int lines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: manrope(size: 13, weight: FontWeight.w700)),
            const SizedBox(height: 6),
            TextField(
              controller: c,
              keyboardType: keyboard,
              maxLines: lines,
              style: manrope(size: 15),
              decoration: fieldDecoration(hint: hint, fill: AppColors.bg, border: AppColors.line),
            ),
          ],
        ),
      );

  /// Okno, v katerem kupec vpiše ponujeno ceno, kraj srečanja in sporočilo.
  Future<_Offer?> _askOffer(EventItem e) {
    final price = TextEditingController(text: '${e.price}');
    final place = TextEditingController();
    final message = TextEditingController();
    return showDialog<_Offer>(
      context: context,
      builder: (dCtx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Zahteva za nakup', style: manrope(size: 18, weight: FontWeight.w800)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Cena vstopnice: ${e.price} €', style: manrope(size: 13, color: AppColors.muted)),
              const SizedBox(height: 12),
              _dialogField('Ponujena cena (€)', price, keyboard: TextInputType.number),
              _dialogField('Kje se dobita?', place, hint: 'npr. Bežigrad, pred vhodom'),
              _dialogField('Sporočilo prodajalcu (neobvezno)', message,
                  hint: 'npr. Pridem ob 18:30', lines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Prekliči')),
          FilledButton(
            onPressed: () => Navigator.pop(
              dCtx,
              _Offer(
                price: int.tryParse(price.text.trim()) ?? -1,
                place: place.text.trim(),
                message: message.text.trim(),
              ),
            ),
            child: const Text('Pošlji zahtevo'),
          ),
        ],
      ),
    );
  }

  Future<void> _request(EventItem e) async {
    final offer = await _askOffer(e);
    if (offer == null) return;
    if (offer.price < 0) {
      _snack('Vpiši veljavno ceno.');
      return;
    }
    setState(() => _busy = true);
    try {
      await _reservations.requestPurchase(
        e,
        offerPrice: offer.price,
        meetingPlace: offer.place,
        message: offer.message,
      );
      _snack('Zahteva je poslana. Prodajalec jo bo potrdil ali zavrnil.');
    } catch (err) {
      _snack(err is StateError ? '${err.message}' : 'Napaka: $err');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(EventItem e) async {
    final ok = await confirmDeleteEvent(context, e);
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<EventItem?>(
        stream: _eventStream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Scaffold(body: Center(child: Text('Napaka: ${snap.error}')));
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          final e = snap.data;
          if (e == null) {
            return Scaffold(
              appBar: AppBar(backgroundColor: AppColors.bg, elevation: 0, foregroundColor: AppColors.ink),
              body: Center(child: Text('Dogodek ni več na voljo.', style: manrope(size: 16))),
            );
          }
          return StreamBuilder<Reservation?>(
            stream: _myReservation,
            builder: (context, rSnap) => _buildEvent(context, e, rSnap.data),
          );
        },
      );

  Widget _actionButton(EventItem e, Reservation? mine, bool manage) {
    String label;
    VoidCallback? onTap;
    if (manage) {
      label = 'To je tvoja vstopnica';
    } else if (mine != null && mine.status == resCompleted) {
      label = 'Nakup zaključen';
    } else if (mine != null && mine.status == resConfirmed) {
      label = 'Rezervirano zate';
    } else if (mine != null && mine.status == resRequested) {
      label = 'Zahteva poslana';
    } else if (e.sold) {
      label = 'Prodano';
    } else if (e.reserved) {
      label = 'Rezervirano';
    } else {
      label = 'Zahtevaj nakup';
      onTap = _busy ? null : () => _request(e);
    }
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.stub,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.sold,
        disabledForegroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: manrope(size: 16, weight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }

  Widget _buildEvent(BuildContext context, EventItem e, Reservation? mine) {
    final manage = e.canManage(uid: _events.currentUid, isAdmin: _isAdmin);
    final statusText = e.sold ? 'Prodano' : (e.reserved ? 'Rezervirano' : 'Na voljo');
    final pillColor = e.sold ? AppColors.sold : (e.reserved ? AppColors.accent : AppColors.greenSoft);
    final stubText = e.sold ? AppColors.ink : Colors.white;

    return Scaffold(
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.bg,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: _actionButton(e, mine, manage),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton.filled(
                    tooltip: 'Nazaj',
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.chevron_left),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.ink,
                      minimumSize: const Size.square(40),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(color: pillColor, borderRadius: BorderRadius.circular(999)),
                    child: Text(statusText, style: manrope(size: 13, weight: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TicketRow(
                stubWidth: 112,
                stubColor: e.sold ? AppColors.soldStub : AppColors.stub,
                bodyColor: e.sold ? AppColors.sold : AppColors.accent,
                stub: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.day, style: manrope(size: 36, weight: FontWeight.w800, color: stubText)),
                    Text(monthDisplay(e.month), style: manrope(size: 14, weight: FontWeight.w700, color: stubText)),
                    if (e.year.isNotEmpty)
                      Text(e.year, style: manrope(size: 13, weight: FontWeight.w600, color: stubText)),
                  ],
                ),
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.title, style: manrope(size: 19, weight: FontWeight.w800, letterSpacing: -0.4)),
                        const SizedBox(height: 6),
                        Text(e.venue, style: manrope(size: 14, weight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Ura', style: manrope(size: 13, weight: FontWeight.w600)),
                            Text(e.time.isEmpty ? '—' : e.time,
                                style: manrope(size: 16, weight: FontWeight.w700)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Cena', style: manrope(size: 13, weight: FontWeight.w600)),
                            Text('${e.price} €', style: manrope(size: 24, weight: FontWeight.w800)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Card(
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(width: 64, height: 64, child: EventImage(url: e.imageUrl)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Slika vstopnice', style: manrope(size: 15, weight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(
                            e.imageUrl.isEmpty ? 'Ni slike' : 'Vidna vsem uporabnikom',
                            style: manrope(size: 13, weight: FontWeight.w600, color: AppColors.soft),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (mine != null && (mine.status == resConfirmed || mine.status == resCompleted)) ...[
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kontakt prodajalca', style: manrope(size: 14, weight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Text(mine.sellerEmail, style: manrope(size: 15, weight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Prodajalec', style: manrope(size: 14, weight: FontWeight.w600, color: AppColors.muted)),
                        Text(e.sellerName, style: manrope(size: 15, weight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _SellerRating(sellerId: e.ownerId),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kako poteka nakup', style: manrope(size: 14, weight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    const _Step('Pošlješ zahtevo za nakup.'),
                    const SizedBox(height: 8),
                    const _Step('Prodajalec zahtevo potrdi ali zavrne.'),
                    const SizedBox(height: 8),
                    const _Step('Po potrditvi vidiš e-pošto prodajalca. Predajo in plačilo se dogovorita med seboj.'),
                    const SizedBox(height: 8),
                    const _Step('Ko vstopnico prejmeš, v "Moji nakupi" potrdi prejem. Nato lahko prodajalca oceniš.'),
                  ],
                ),
              ),
              if (manage) ...[
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => EventFormScreen(existing: e)),
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Uredi'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.ink,
                          side: const BorderSide(color: AppColors.line),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _delete(e),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Izbriši'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Vrstica z oceno prodajalca, posodablja se v živo.
class _SellerRating extends StatefulWidget {
  const _SellerRating({required this.sellerId});
  final String sellerId;

  @override
  State<_SellerRating> createState() => _SellerRatingState();
}

class _SellerRatingState extends State<_SellerRating> {
  late final Stream<RatingSummary> _stream = ReservationService().watchSellerRating(widget.sellerId);

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Ocena', style: manrope(size: 14, weight: FontWeight.w600, color: AppColors.muted)),
          StreamBuilder<RatingSummary>(
            stream: _stream,
            builder: (context, s) => Text(
              s.data?.label ?? '…',
              style: manrope(size: 15, weight: FontWeight.w700),
            ),
          ),
        ],
      );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: child,
      );
}

class _Step extends StatelessWidget {
  const _Step(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6, right: 10),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(color: AppColors.accentText, shape: BoxShape.circle),
          ),
          Expanded(child: Text(text, style: manrope(size: 14, weight: FontWeight.w500, color: AppColors.soft))),
        ],
      );
}

class _Offer {
  const _Offer({required this.price, required this.place, required this.message});
  final int price;
  final String place;
  final String message;
}
