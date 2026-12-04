import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import 'press_scale.dart';

/// Tombol utama berbentuk pil dengan gradien indigo khas alur masuk.
///
/// Mockup auth memakai CTA gradien penuh dengan panah di kanan. Material
/// `FilledButton` tidak mendukung gradien tanpa merusak overlay ripple/disabled,
/// jadi widget ini menyusun `Material` + `Ink` + `InkWell` sendiri dengan tetap
/// memenuhi target sentuh 48 dp, semantics tombol, dan state loading.
class GradientPillButton extends StatelessWidget {
  const GradientPillButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.loading = false,
    this.height = 52,
  });

  /// Label tampil dan label screen reader.
  final String label;

  /// Null berarti nonaktif.
  final VoidCallback? onPressed;

  /// Ikon di kanan label (mis. panah). Sembunyi saat loading.
  final IconData? icon;

  /// Menampilkan spinner dan menonaktifkan tombol.
  final bool loading;

  final double height;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null && !loading;
    final radius = BorderRadius.circular(height / 2);

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: PressScale(
          enabled: enabled,
          child: SizedBox(
            height: height,
            child: Material(
              color: Colors.transparent,
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      BrandColors.headerViolet,
                      BrandColors.headerVioletLight,
                    ],
                  ),
                  boxShadow: enabled
                      ? [
                          BoxShadow(
                            color: BrandColors.headerViolet.withValues(
                              alpha: 0.28,
                            ),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                            spreadRadius: -6,
                          ),
                        ]
                      : null,
                ),
                child: InkWell(
                  borderRadius: radius,
                  onTap: enabled ? onPressed : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignTokens.spaceXl,
                    ),
                    child: Center(
                      child: loading
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelLarge?.copyWith(
                                      color: colorScheme.onPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (icon != null) ...[
                                  const SizedBox(width: DesignTokens.spaceSm),
                                  Icon(
                                    icon,
                                    size: 19,
                                    color: colorScheme.onPrimary,
                                  ),
                                ],
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
