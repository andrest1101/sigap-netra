import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Motif "bukaan lensa" di latar Beranda.
///
/// Versi v3.2 memakai tiga **busur** dengan panjang dan ketebalan berbeda,
/// deretan titik blade diafragma, serta sapuan radial lembut. Motif sengaja
/// tidak meniru lingkaran polos mockup: ia tetap membaca sebagai lensa
/// SIGAP-NETRA, bukan dekorasi generik.
///
/// Widget ini selalu dekoratif: `IgnorePointer` + `ExcludeSemantics`, dipotong
/// ke batas ukurannya agar tidak menimbulkan overflow, dan opasitasnya rendah
/// supaya kontras teks tidak turun.
class ApertureBackdrop extends StatelessWidget {
  const ApertureBackdrop({
    super.key,
    this.color,
    this.accentColor,
    this.opacity = DesignTokens.apertureOpacity,
    this.wash = true,
  });

  /// Warna garis; default `primary` tema.
  final Color? color;

  /// Warna titik blade; default `tertiary` tema (Lensa Amber).
  final Color? accentColor;

  /// Pengali opasitas dasar. 0 = tidak terlihat.
  final double opacity;

  /// Sapuan radial lembut di belakang busur. Matikan pada latar sudah berwarna.
  final bool wash;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = color ?? scheme.primary;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ClipRect(
          child: CustomPaint(
            painter: _AperturePainter(
              color: base.withValues(alpha: opacity),
              accent: (accentColor ?? scheme.tertiary).withValues(
                alpha: opacity * 1.5,
              ),
              wash: wash,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _AperturePainter extends CustomPainter {
  const _AperturePainter({
    required this.color,
    required this.accent,
    required this.wash,
  });

  final Color color;
  final Color accent;
  final bool wash;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final center = Offset(size.width * 0.92, size.height * 0.04);
    final maxRadius = size.width * 0.62;

    if (wash) {
      final rect = Rect.fromCircle(center: center, radius: maxRadius * 1.3);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            // `withValues` MENGGANTI alpha (bukan mengalikan). Tanpa `color.a`
            // sapuan jadi 0.9 dan menutupi warna kartu — regresi visual.
            colors: [
              color.withValues(alpha: color.a * 0.9),
              color.withValues(alpha: 0),
            ],
          ).createShader(rect),
      );
    }

    // Busur konsentris dengan sudut mulai/sapuan berbeda: tiga lapis yang
    // tidak pernah tampak sebagai tiga lingkaran identik (variasi dekorasi).
    const arcs = <(double, double, double, double)>[
      (1.0, 0.22, 4.2, 1.4),
      (0.78, 2.75, 3.1, 1.1),
      (0.56, 0.85, 2.3, 0.9),
    ];
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final arc in arcs) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: maxRadius * arc.$1),
        arc.$2,
        arc.$3,
        false,
        stroke
          ..strokeWidth = arc.$4
          ..color = color,
      );
    }

    // Tujuh titik blade diafragma mengikuti busur dalam — aksen Amber.
    final bladeRadius = maxRadius * 0.42;
    final bladeSize = (maxRadius * 0.014).clamp(1.2, 2.8);
    for (var i = 0; i < 7; i++) {
      canvas.drawCircle(
        center + Offset.fromDirection(-1.3 + i * 0.42, bladeRadius),
        bladeSize,
        Paint()..color = accent,
      );
    }

    // Titik fokus di pusat optics.
    canvas.drawCircle(
      center,
      (maxRadius * 0.035).clamp(2.0, 4.0),
      Paint()..color = accent,
    );

    // Sapuan kecil di sudut kiri bawah agar dekorasi tidak hanya bertumpu
    // di satu sudut (keseimbangan komposisi saat konten panjang).
    final counter = Offset(size.width * 0.04, size.height * 0.98);
    canvas.drawArc(
      Rect.fromCircle(center: counter, radius: size.width * 0.26),
      math.pi * 0.55,
      math.pi * 0.85,
      false,
      stroke
        ..color = color.withValues(alpha: color.a * 0.7)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _AperturePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.accent != accent ||
        oldDelegate.wash != wash;
  }
}
