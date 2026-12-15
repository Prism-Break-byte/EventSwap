import 'package:flutter/material.dart';
import '../models/event.dart';
import '../theme.dart';
import 'event_image.dart';

/// Kartica dogodka: slika zgoraj, datum v beli znački, cena in status spodaj.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.onTap, this.onLongPress});
  final EventItem event;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final String statusText;
    final Color statusBg;
    final Color statusFg;
    if (event.sold) {
      statusText = 'Prodano';
      statusBg = AppColors.bg;
      statusFg = AppColors.muted;
    } else if (event.reserved) {
      statusText = 'Rezervirano';
      statusBg = AppColors.accent;
      statusFg = AppColors.accentText;
    } else {
      statusText = 'Na voljo';
      statusBg = AppColors.greenSoft;
      statusFg = AppColors.green;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 120,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      EventImage(url: event.imageUrl),
                      Positioned(
                        left: 8,
                        top: 8,
                        child: _DateBadge(day: event.day, month: monthShort(event.month)),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  child: Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: manrope(size: 15, weight: FontWeight.w700, letterSpacing: -0.2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 2, 12, 0),
                  child: Text(
                    event.venue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: manrope(size: 13, color: AppColors.muted),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _Chip('${event.price} €', bg: AppColors.accent, fg: AppColors.accentText),
                      _Chip(statusText, bg: statusBg, fg: statusFg),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.day, required this.month});
  final String day;
  final String month;

  @override
  Widget build(BuildContext context) => Container(
        width: 46,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(day, style: manrope(size: 17, weight: FontWeight.w800)),
            Text(month, style: manrope(size: 11, weight: FontWeight.w600, color: AppColors.muted)),
          ],
        ),
      );
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, {required this.bg, required this.fg});
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Text(label, style: manrope(size: 12, weight: FontWeight.w600, color: fg)),
      );
}
