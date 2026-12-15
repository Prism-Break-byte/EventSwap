import 'package:flutter/material.dart';
import '../theme.dart';

enum AppTab { home, profile }

/// Spodnja navigacija. Aktivni zavihek ni klikabilen.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.active,
    this.onHome,
    this.onProfile,
    this.onPublish,
  });

  final AppTab active;
  final VoidCallback? onHome;
  final VoidCallback? onProfile;
  final VoidCallback? onPublish;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.bg,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              label: 'Začetna',
              active: active == AppTab.home,
              onTap: active == AppTab.home ? null : onHome,
            ),
            _NavItem(icon: Icons.add, label: 'Objavi', onTap: onPublish),
            _NavItem(
              icon: Icons.person_outline,
              label: 'Moj profil',
              active: active == AppTab.profile,
              onTap: active == AppTab.profile ? null : onProfile,
            ),
          ],
        ),
      );
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, this.active = false, this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.ink : AppColors.muted;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(height: 3, width: 32, color: active ? AppColors.accent : Colors.transparent),
            const SizedBox(height: 8),
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(label, style: manrope(size: 13, weight: active ? FontWeight.w700 : FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}
