import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Latar header ungu bergelombang v4 (mockup SIGAP-NETRA).
///
/// Dipakai sebagai `flexibleSpace` `SliverAppBar` pada tab akar Beranda.
/// Bidang lengkung berlapis yang sederhana mengikuti dekorasi mockup tanpa
/// menambahkan ornamen lensa, garis, atau glow yang ramai.
/// Widget ini murni dekoratif: tidak menangkap sentuhan dan tidak dibacakan
/// screen reader — judul, tagline, dan aksi tetap widget tersendiri di app bar.
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    this.start = BrandColors.headerViolet,
    this.end = BrandColors.headerVioletLight,
    this.bottomInset = 0,
  });

  final Color start;
  final Color end;

  /// Ruang di tepi bawah (dp) yang dibiarkan tanpa gelombang.
  ///
  /// Dipakai tab Validasi: garis progres 3 dp duduk di tepi bawah header, jadi
  /// gelombang ditarik naik sebesar itu agar tidak menumpuk di bawah garis.
  final double bottomInset;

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
            painter: _HeaderWavePainter(bottomInset: bottomInset),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _HeaderWavePainter extends CustomPainter {
  const _HeaderWavePainter({this.bottomInset = 0});

  final double bottomInset;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final shapes = Paint()..color = const Color(0x18FFFFFF);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.80, size.height * 0.20),
        width: size.width * 0.82,
        height: size.height * 1.52,
      ),
      shapes,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.95, size.height * 0.53),
        width: size.width * 0.62,
        height: size.height * 1.18,
      ),
      Paint()..color = const Color(0x14AEB7FF),
    );

    // Satu bidang gelombang rendah di tepi bawah, seperti peralihan header
    // mockup ke permukaan konten yang terang. `bottomInset` menyisakan ruang
    // untuk garis progres agar tidak bertumpuk.
    final waveBottom = (size.height - bottomInset).clamp(0.0, size.height);
    final wave = Path()
      ..moveTo(0, size.height * 0.88)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.72,
        size.width * 0.60,
        size.height * 1.08,
        size.width,
        size.height * 0.80,
      )
      ..lineTo(size.width, waveBottom)
      ..lineTo(0, waveBottom)
      ..close();
    canvas.drawPath(wave, Paint()..color = const Color(0x22FFFFFF));
  }

  @override
  bool shouldRepaint(covariant _HeaderWavePainter oldDelegate) =>
      oldDelegate.bottomInset != bottomInset;
}
