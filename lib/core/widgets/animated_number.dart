import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../utils/motion_policy.dart';

/// Angka yang berhitung halus saat nilainya berubah.
///
/// Dipakai untuk KPI ringkasan (menunggu, kecocokan) agar perubahan data
/// terasa hidup tanpa perlu paket animasi tambahan. Saat sistem meminta
/// kurangi animasi, nilai akhir langsung ditampilkan.
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber({
    required this.value,
    required this.formatter,
    super.key,
    this.style,
    this.textAlign,
    this.maxLines = 1,
  });

  /// Nilai target. Animasi selalu bergerak menuju angka ini.
  final double value;

  /// Mengubah nilai animasi menjadi teks (mis. pembulatan + satuan).
  final String Function(double value) formatter;

  final TextStyle? style;
  final TextAlign? textAlign;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (style ?? Theme.of(context).textTheme.titleLarge)
        ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final duration = MotionPolicy.duration(context, DesignTokens.animationSlow);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: duration,
      curve: MotionPolicy.curve(context),
      builder: (context, animated, _) {
        return Text(
          formatter(animated),
          style: effectiveStyle,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}
