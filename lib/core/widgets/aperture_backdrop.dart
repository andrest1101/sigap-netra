import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Motif "bukaan lensa" di latar Beranda.
///
/// Tiga cincin tipis dan satu titik fokus digambar di sudut kanan atas dengan
/// opasitas rendah. Tujuannya memberi tekstur khas SIGAP-NETRA tanpa gradien
/// header, tanpa foto, dan tanpa mengganggu kontras teks. Widget ini selalu
/// dekoratif: `IgnorePointer` + `ExcludeSemantics`, dan dipotong ke batas
/// ukurannya agar tidak menimbulkan overflow.
class ApertureBackdrop extends StatelessWidget {
  const ApertureBackdrop({
    super.key,
    this.color,
    this.opacity = DesignTokens.apertureOpacity,
  });

  /// Warna garis; default `primary` tema.
  final Color? color;

  /// Pengali opasitas dasar. 0 = tidak terlihat.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final base = color ?? Theme.of(context).colorScheme.primary;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ClipRect(
          child: CustomPaint(
            painter: _AperturePainter(
              color: base.withValues(alpha: opacity),
              focusColor: base.withValues(alpha: opacity * 1.6),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _AperturePainter extends CustomPainter {
  const _AperturePainter({required this.color, required this.focusColor});

  final Color color;
  final Color focusColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final center = Offset(size.width * 0.92, size.height * 0.04);
    final maxRadius = size.width * 0.62;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color;

    // Tiga cincin konsentris: bahasa visual "lensa" yang sama dengan LensRing.
    for (final factor in const [1.0, 0.78, 0.56]) {
      canvas.drawCircle(center, maxRadius * factor, stroke);
    }

    // Titik fokus kecil di pusat cincin.
    canvas.drawCircle(
      center,
      (maxRadius * 0.035).clamp(2.0, 4.0),
      Paint()
        ..style = PaintingStyle.fill
        ..color = focusColor,
    );
  }

  @override
  bool shouldRepaint(covariant _AperturePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.focusColor != focusColor;
  }
}
