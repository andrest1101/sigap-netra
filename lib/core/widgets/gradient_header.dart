import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Latar header ungu bergelombang v4 (mockup SIGAP-NETRA).
///
/// Dipakai sebagai `flexibleSpace` `SliverAppBar` pada tab akar Beranda.
/// Gelombang putih/lavender dan sapuan radial memberi kedalaman seperti
/// header mockup tanpa menjadikan header foto.
/// Widget ini murni dekoratif: tidak menangkap sentuhan dan tidak dibacakan
/// screen reader — judul, tagline, dan aksi tetap widget tersendiri di app bar.
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    this.start = BrandColors.headerViolet,
    this.end = BrandColors.headerVioletLight,
  });

  final Color start;
  final Color end;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [start, end, BrandColors.headerViolet],
              stops: const [0, 0.56, 1],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: CustomPaint(
            painter: const _HeaderWavePainter(),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _HeaderWavePainter extends CustomPainter {
  const _HeaderWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: [const Color(0x668D91FF), Colors.transparent],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.76, size.height * 0.86),
              radius: size.width * 0.66,
            ),
          );
    canvas.drawRect(Offset.zero & size, glow);

    final band = <({double top, double amp, Color color})>[
      (
        top: size.height * 0.71,
        amp: size.height * 0.20,
        color: const Color(0x40FFFFFF),
      ),
      (
        top: size.height * 0.88,
        amp: size.height * 0.16,
        color: const Color(0x66FFFFFF),
      ),
    ];

    for (final item in band) {
      final path = Path()
        ..moveTo(0, item.top)
        ..cubicTo(
          size.width * 0.24,
          item.top - item.amp,
          size.width * 0.56,
          item.top + item.amp * 0.75,
          size.width,
          item.top - item.amp * 0.4,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = item.color);
    }

    // Sapuan lengkung transparan lebar di belakang identitas, seperti
    // bidang radial pada mockup (bukan motif lensa konsentris yang dominan).
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width * 0.49, size.height * 0.18),
        radius: size.width * 0.54,
      ),
      0.9,
      2.1,
      false,
      Paint()
        ..color = const Color(0x1EFFFFFF)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _HeaderWavePainter oldDelegate) => false;
}
