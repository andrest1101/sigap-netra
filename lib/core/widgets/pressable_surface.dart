import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../utils/motion_policy.dart';

/// Reusable interaction feedback for tappable cards and action rows.
///
/// Keeps Material's native ink/focus behavior and adds a restrained press-in
/// scale. It does not animate layout or move neighboring content.
class PressableSurface extends StatefulWidget {
  const PressableSurface({
    required this.child,
    required this.onTap,
    super.key,
    this.borderRadius,
    this.customBorder,
    this.pressedScale = 0.985,
  }) : assert(
         borderRadius == null || customBorder == null,
         'Gunakan borderRadius atau customBorder, bukan keduanya.',
       );

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;

  /// Bentuk ripple khusus (mis. `StadiumBorder` pada tombol pil).
  ///
  /// Saling eksklusif dengan [borderRadius] karena `InkWell` hanya menerima
  /// salah satunya.
  final ShapeBorder? customBorder;

  /// Skala saat ditekan. Default 1,5% lebih kecil agar terasa "turun" tanpa
  /// menggeser layout atau mengubah target sentuh.
  final double pressedScale;

  @override
  State<PressableSurface> createState() => _PressableSurfaceState();
}

class _PressableSurfaceState extends State<PressableSurface> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final reduceMotion = MotionPolicy.reduceAnimations(context);
    final scale = enabled && _pressed && !reduceMotion
        ? widget.pressedScale
        : 1.0;

    return InkWell(
      onTap: widget.onTap,
      borderRadius: widget.borderRadius,
      customBorder: widget.customBorder,
      onHighlightChanged: enabled
          ? (pressed) {
              if (_pressed != pressed) setState(() => _pressed = pressed);
            }
          : null,
      child: AnimatedScale(
        scale: scale,
        duration: MotionPolicy.duration(context, DesignTokens.animationFast),
        curve: MotionPolicy.curve(context),
        child: widget.child,
      ),
    );
  }
}
