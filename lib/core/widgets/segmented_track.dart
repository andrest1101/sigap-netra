import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../utils/motion_policy.dart';

/// Satu pilihan pada [SegmentedTrack].
///
/// [value] dibandingkan dengan `==`, jadi enum dan nilai primitif bisa dipakai
/// langsung tanpa harus Equatable.
@immutable
class SegmentedTrackOption<T> {
  const SegmentedTrackOption({
    required this.value,
    required this.label,
    required this.icon,
  });

  final T value;
  final String label;
  final IconData icon;
}

/// Track pil bergaya stadium dengan thumb putih yang meluncur.
///
/// Dipakai filter Validasi (Gabungan/Uang/Menu-Teks) dan segmen Riwayat
/// (Daftar/Statistik) supaya bahasa bentuknya identik. Bukan `SegmentedButton`
/// kotak bergaris.
///
/// Seluruh permukaan segmen adalah target sentuh: `crossAxisAlignment.stretch`
/// pada baris segmen memaksa `InkWell` mengisi tinggi track 40 dp, bukan hanya
/// pita setinggi ikon/label di tengahnya.
class SegmentedTrack<T> extends StatelessWidget {
  const SegmentedTrack({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
    this.height = 48,
  });

  final List<SegmentedTrackOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Tinggi track. Thumb selalu 8 dp lebih pendek (padding 4 dp di atas dan
  /// bawah), mengikuti spesifikasi 48/40 dp.
  final double height;

  static const double _inset = DesignTokens.spaceXs;

  @override
  Widget build(BuildContext context) {
    assert(options.isNotEmpty, 'SegmentedTrack butuh minimal satu pilihan.');
    final scheme = Theme.of(context).colorScheme;

    return Container(
      height: height,
      padding: const EdgeInsets.all(_inset),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = options.length;
          final thumbWidth = constraints.maxWidth / count;
          final thumbHeight = height - (_inset * 2);
          final selectedIndex = options.indexWhere(
            (option) => option.value == selected,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              if (selectedIndex >= 0)
                AnimatedAlign(
                  alignment:
                      AlignmentGeometry.lerp(
                        Alignment.centerLeft,
                        Alignment.centerRight,
                        count == 1 ? 0.0 : selectedIndex / (count - 1),
                      ) ??
                      Alignment.centerLeft,
                  duration: MotionPolicy.duration(
                    context,
                    DesignTokens.animationMedium,
                  ),
                  curve: MotionPolicy.curve(context),
                  child: Container(
                    width: thumbWidth,
                    height: thumbHeight,
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: DesignTokens.softShadow,
                    ),
                  ),
                ),
              // `stretch` adalah kunci perbaikan area sentuh: tanpa ini tiap
              // InkWell hanya setinggi konten (~18 dp) di tengah thumb 40 dp.
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final option in options)
                    _Segment<T>(
                      option: option,
                      active: option.value == selected,
                      onTap: option.value == selected
                          ? null
                          : () => onChanged(option.value),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({required this.option, required this.active, this.onTap});

  final SegmentedTrackOption<T> option;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = active ? scheme.primary : scheme.onSurfaceVariant;

    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DesignTokens.spaceXs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(option.icon, size: 16, color: foreground),
                  const SizedBox(width: 6),
                  Flexible(
                    // Label tetap utuh pada teks sistem 1,3x: mengecil
                    // proporsional, bukan terpotong elipsis.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        option.label,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: foreground,
                              fontWeight: active
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
