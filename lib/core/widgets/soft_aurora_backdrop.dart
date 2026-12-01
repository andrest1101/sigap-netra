import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Latar "aurora lavender" untuk alur masuk (login, lupa sandi, onboarding).
///
/// Mockup auth owner memakai latar ungu lembut dengan bidang lengkung dan
/// gelombang tipis. Widget ini menghadirkannya memakai warna tema (bukan
/// gambar latar beresolusi tinggi) sehingga tetap ringan, tajam di semua
/// kerapatan layar, dan konsisten dengan identitas "Lensa" SIGAP-NETRA.
///
/// Dekoratif murni: [IgnorePointer] + [ExcludeSemantics], tidak menangkap
/// sentuhan, dan opasitasnya rendah agar kontras teks tetap aman.
class SoftAuroraBackdrop extends StatelessWidget {
  const SoftAuroraBackdrop({super.key, this.intensity = 1, this.wave = true});

  /// Pengali kekuatan dekorasi (0 = polos). Dipakai onboarding yang latarnya
  /// sebagian besar sudah ditutup ilustrasi.
  final double intensity;

  /// Tampilkan gelombang lavender di tepi bawah layar.
  final bool wave;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = BrandColors.background;
    final strength = intensity.clamp(0.0, 1.0);

    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(base, scheme.primary, 0.10 * strength)!,
                  base,
                  Color.lerp(base, scheme.primary, 0.03 * strength)!,
                ],
                stops: const [0, 0.48, 1],
              ),
            ),
            child: CustomPaint(
              painter: _AuroraPainter(
                color: scheme.primary,
                wave: wave,
                intensity: strength,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  const _AuroraPainter({
    required this.color,
    required this.wave,
    required this.intensity,
  });

  final Color color;
  final bool wave;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || intensity <= 0) return;

    // Dua bidang lengkung lembut: kiri atas dan kanan tengah. Tidak memakai
    // lingkaran penuh agar tidak terbaca sebagai ornamen generik.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.04, size.height * 0.02),
        width: size.width * 1.05,
        height: size.height * 0.42,
      ),
      Paint()..color = color.withValues(alpha: 0.055 * intensity),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 1.02, size.height * 0.34),
        width: size.width * 0.86,
        height: size.height * 0.5,
      ),
      Paint()..color = color.withValues(alpha: 0.04 * intensity),
    );

    if (wave) {
      final wavePath = Path()
        ..moveTo(0, size.height * 0.93)
        ..cubicTo(
          size.width * 0.26,
          size.height * 0.86,
          size.width * 0.62,
          size.height * 1.01,
          size.width,
          size.height * 0.90,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        wavePath,
        Paint()..color = color.withValues(alpha: 0.035 * intensity),
      );

      final highlight = Path()
        ..moveTo(0, size.height * 0.97)
        ..cubicTo(
          size.width * 0.34,
          size.height * 0.90,
          size.width * 0.70,
          size.height * 1.02,
          size.width,
          size.height * 0.95,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        highlight,
        Paint()..color = Colors.white.withValues(alpha: 0.30 * intensity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.wave != wave ||
        oldDelegate.intensity != intensity;
  }
}
