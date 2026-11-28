import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Mini-grafik batang untuk tren beberapa hari.
///
/// Sengaja ringan: hanya `CustomPaint`, tanpa sumbu dan tanpa label angka agar
/// tidak bersaing dengan KPI utama. Nilai terakhir disorot dengan warna aksen.
/// Satu label semantik diberikan pemanggil supaya pembaca layar tetap mendapat
/// ringkasan tren, bukan deretan batang tanpa makna.
class TrendSparkline extends StatelessWidget {
  const TrendSparkline({
    required this.values,
    super.key,
    this.height = DesignTokens.trendHeight,
    this.color,
    this.highlightColor,
    this.semanticsLabel,
  });

  /// Nilai per hari, urut lama → baru.
  final List<int> values;

  final double height;
  final Color? color;
  final Color? highlightColor;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chart = SizedBox(
      height: height,
      child: CustomPaint(
        painter: _SparklinePainter(
          values: values,
          barColor: color ?? scheme.primary,
          highlightColor: highlightColor ?? scheme.tertiary,
        ),
        child: const SizedBox.expand(),
      ),
    );

    final label = semanticsLabel;
    return label == null ? chart : Semantics(label: label, child: chart);
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.values,
    required this.barColor,
    required this.highlightColor,
  });

  final List<int> values;
  final Color barColor;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.isEmpty) return;

    var maxValue = 0;
    for (final value in values) {
      if (value > maxValue) maxValue = value;
    }
    final safeMax = maxValue <= 0 ? 1 : maxValue;

    const gap = 6.0;
    // Batang dibatasi 22 dp dengan ujung 6 dp lalu grupnya dipusatkan.
    // Batas lama 32 dp + radius setengah lebar membuat tujuh batang tampak
    // sebagai deretan pil, bukan grafik (terlihat jelas di golden tablet).
    final slot = (size.width - gap * (values.length - 1)) / values.length;
    final barWidth = slot.clamp(5.0, 22.0);
    final totalWidth = barWidth * values.length + gap * (values.length - 1);
    final startX = (size.width - totalWidth) / 2;
    final radius = const Radius.circular(6);

    // Garis dasar tipis memberi konteks sumbu tanpa label buatan.
    canvas.drawLine(
      Offset(0, size.height - 1),
      Offset(size.width, size.height - 1),
      Paint()
        ..color = barColor.withValues(alpha: 0.12)
        ..strokeWidth = 1,
    );

    for (var i = 0; i < values.length; i++) {
      final value = values[i];
      final normalized = value / safeMax;
      final barHeight = value <= 0 ? 2.0 : (size.height - 6) * normalized + 6;
      final rect = Rect.fromLTWH(
        startX + i * (barWidth + gap),
        size.height - barHeight,
        barWidth,
        barHeight,
      );
      final isLatest = i == values.length - 1;
      final paint = Paint()
        ..color = value <= 0
            ? barColor.withValues(alpha: 0.16)
            : isLatest
            ? highlightColor
            : barColor.withValues(alpha: 0.42);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return !listEquals(oldDelegate.values, values) ||
        oldDelegate.barColor != barColor ||
        oldDelegate.highlightColor != highlightColor;
  }
}
