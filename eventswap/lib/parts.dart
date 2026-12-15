import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'theme.dart';

/// Pot do logotipa (datoteka mora biti v assets/images/).
const kLogoAsset = 'assets/images/logo.png';

/// Pot do uradnega Google "G" (SVG, datoteka mora biti v assets/images/).
const kGoogleAsset = 'assets/images/google_g.svg';

/// Logotip EventSwap. size je višina v pikslih.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
        kLogoAsset,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(Icons.confirmation_number, size: size, color: AppColors.stub),
      );
}

/// Logotip z besedilom. Slika je samo ikona, zato velikost povečamo.
class Lockup extends StatelessWidget {
  const Lockup({super.key, this.size = 40, this.word = 24});
  final double size;
  final double word;

  @override
  Widget build(BuildContext context) => LogoMark(size: size * 1.6);
}

/// Uradni Google "G" za gumbe za prijavo in registracijo.
class GoogleGlyph extends StatelessWidget {
  const GoogleGlyph({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(kGoogleAsset, height: size, width: size);
}

/// Izrez na robu vstopnice: barva ozadja, da izgleda kot luknja.
class Notch extends StatelessWidget {
  const Notch({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.square(
        dimension: 20,
        child: DecoratedBox(decoration: BoxDecoration(color: AppColors.bg, shape: BoxShape.circle)),
      );
}

/// Črtkana perforacija (vodoravna ali navpična).
class Dashes extends StatelessWidget {
  const Dashes({super.key, this.vertical = false, this.color = const Color(0x80111827)});
  final bool vertical;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: vertical ? const Size(2, double.infinity) : const Size(double.infinity, 2),
        painter: _DashPainter(color, vertical),
      );
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color, this.vertical);
  final Color color;
  final bool vertical;

  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = color..strokeWidth = vertical ? s.width : s.height;
    final end = vertical ? s.height : s.width;
    for (var d = 0.0; d < end; d += 8) {
      final a = vertical ? Offset(s.width / 2, d) : Offset(d, s.height / 2);
      final b = vertical ? Offset(s.width / 2, d + 4) : Offset(d + 4, s.height / 2);
      c.drawLine(a, b, p);
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.color != color || old.vertical != vertical;
}

/// Vstopnica: obarvana "štampiljka" levo, telo desno, zarezi na stiku.
class TicketRow extends StatelessWidget {
  const TicketRow({
    super.key,
    required this.stub,
    required this.body,
    this.stubWidth = 88,
    this.stubColor = AppColors.stub,
    this.bodyColor = AppColors.accent,
  });
  final Widget stub;
  final Widget body;
  final double stubWidth;
  final Color stubColor;
  final Color bodyColor;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: stubWidth,
                  decoration: BoxDecoration(
                    color: stubColor,
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                  ),
                  child: Stack(children: [
                    Center(child: stub),
                    const Positioned(right: 0, top: 14, bottom: 14, child: Dashes(vertical: true, color: Color(0x80FFFFFF))),
                  ]),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    decoration: BoxDecoration(
                      color: bodyColor,
                      borderRadius: const BorderRadius.horizontal(right: Radius.circular(16)),
                    ),
                    child: body,
                  ),
                ),
              ],
            ),
            Positioned(left: stubWidth - 10, top: -10, child: const Notch()),
            Positioned(left: stubWidth - 10, bottom: -10, child: const Notch()),
          ],
        ),
      );
}
