import 'package:flutter/material.dart';
import '../models/reservation.dart';
import '../services/reservation_service.dart';
import '../theme.dart';

const _starColor = Color(0xFFF5B000);

/// Moji nakupi in prodaje: zahteve, potrditve, kontakt in ocene.
class TradesScreen extends StatelessWidget {
  const TradesScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            elevation: 0,
            foregroundColor: AppColors.ink,
            title: Text('Moji nakupi in prodaje', style: manrope(size: 18, weight: FontWeight.w800)),
            bottom: const TabBar(
              tabs: [Tab(text: 'Nakupi'), Tab(text: 'Prodaje')],
            ),
          ),
          body: const TabBarView(
            children: [
              _TradeList(asBuyer: true),
              _TradeList(asBuyer: false),
            ],
          ),
        ),
      );
}

class _TradeList extends StatefulWidget {
  const _TradeList({required this.asBuyer});
  final bool asBuyer;

  @override
  State<_TradeList> createState() => _TradeListState();
}

class _TradeListState extends State<_TradeList> {
  final _service = ReservationService();
  late final Stream<List<Reservation>> _stream =
      widget.asBuyer ? _service.watchMyPurchases() : _service.watchMySales();
  late final Stream<Set<String>> _rated = _service.watchMyRatedIds();

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _onAction(Reservation r, String action) async {
    try {
      switch (action) {
        case 'confirm':
          await _service.confirm(r);
          _snack('Rezervacija potrjena. Kupec zdaj vidi tvojo e-pošto.');
        case 'reject':
          await _service.reject(r);
          _snack('Zahteva je zavrnjena.');
        case 'cancel':
          await _service.cancel(r);
          _snack('Rezervacija je preklicana.');
        case 'complete':
          await _service.complete(r);
          _snack('Nakup je zaključen. Zdaj lahko prodajalca oceniš.');
        case 'rate':
          await _rate(r);
      }
    } catch (e) {
      _snack(e is StateError ? '${e.message}' : 'Napaka: $e');
    }
  }

  Future<void> _rate(Reservation r) async {
    int stars = 5;
    final comment = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (sCtx, setDialog) => AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Oceni prodajalca', style: manrope(size: 18, weight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(r.eventTitle, style: manrope(size: 14, color: AppColors.muted)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      onPressed: () => setDialog(() => stars = i),
                      icon: Icon(
                        i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: _starColor,
                        size: 32,
                      ),
                    ),
                ],
              ),
              TextField(
                controller: comment,
                maxLength: 300,
                maxLines: 3,
                decoration: fieldDecoration(
                  hint: 'Komentar (neobvezno)',
                  fill: AppColors.bg,
                  border: AppColors.line,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('Prekliči')),
            FilledButton(onPressed: () => Navigator.pop(dCtx, true), child: const Text('Pošlji')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await _service.rateSeller(r, stars: stars, comment: comment.text.trim());
    _snack('Hvala za oceno!');
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Reservation>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Napaka: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final items = snap.data!;
          if (items.isEmpty) {
            return Center(
              child: Text(
                widget.asBuyer ? 'Še nimaš nakupov.' : 'Še nimaš prodaj.',
                style: manrope(size: 15, color: AppColors.muted),
              ),
            );
          }
          return StreamBuilder<Set<String>>(
            stream: _rated,
            builder: (context, ratedSnap) {
              final rated = ratedSnap.data ?? <String>{};
              return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final r = items[i];
                  return _ReservationCard(
                    r: r,
                    asBuyer: widget.asBuyer,
                    rated: rated.contains(r.id),
                    onAction: (action) => _onAction(r, action),
                  );
                },
              );
            },
          );
        },
      );
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.r,
    required this.asBuyer,
    required this.rated,
    required this.onAction,
  });
  final Reservation r;
  final bool asBuyer;
  final bool rated;
  final void Function(String action) onAction;

  Widget _btn(String label, String action, {bool outlined = false}) {
    final onTap = () => onAction(action);
    if (outlined) {
      return OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(label),
      );
    }
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.stub,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showContact = r.status == resConfirmed || r.status == resCompleted;
    final contactLabel = asBuyer ? 'Prodajalec' : 'Kupec';
    final contact = asBuyer ? r.sellerEmail : r.buyerEmail;

    final buttons = <Widget>[];
    if (asBuyer) {
      if (r.status == resRequested) {
        buttons.add(_btn('Prekliči zahtevo', 'cancel', outlined: true));
      } else if (r.status == resConfirmed) {
        buttons.add(_btn('Prejel sem vstopnico', 'complete'));
        buttons.add(_btn('Prekliči', 'cancel', outlined: true));
      } else if (r.status == resCompleted && !rated) {
        buttons.add(_btn('Oceni prodajalca', 'rate'));
      } else if (r.status == resCompleted) {
        buttons.add(Text('Ocenjeno', style: manrope(size: 13, weight: FontWeight.w700, color: AppColors.green)));
      }
    } else {
      if (r.status == resRequested) {
        buttons.add(_btn('Potrdi', 'confirm'));
        buttons.add(_btn('Zavrni', 'reject', outlined: true));
      } else if (r.status == resConfirmed) {
        buttons.add(_btn('Prekliči rezervacijo', 'cancel', outlined: true));
      }
    }

    return Container(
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
                child: Text(
                  r.eventTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: manrope(size: 16, weight: FontWeight.w800),
                ),
              ),
              Text('${r.price} €', style: manrope(size: 15, weight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(999)),
            child: Text(
              r.statusLabel,
              style: manrope(size: 12, weight: FontWeight.w700, color: AppColors.accentText),
            ),
          ),
          if (r.meetingPlace.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Ponudba: ${r.offerPrice} € (cena ${r.price} €)',
              style: manrope(size: 14, weight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text('Kraj: ${r.meetingPlace}', style: manrope(size: 14, weight: FontWeight.w600)),
            if (r.message.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text('Sporočilo: ${r.message}', style: manrope(size: 14, color: AppColors.soft)),
            ],
          ],
          if (showContact) ...[
            const SizedBox(height: 10),
            Text('$contactLabel: $contact', style: manrope(size: 14, weight: FontWeight.w600)),
          ],
          if (buttons.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: buttons),
          ],
        ],
      ),
    );
  }
}
