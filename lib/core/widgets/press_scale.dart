import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../utils/motion_policy.dart';

/// Skala tekan untuk tombol yang menggambar sendiri latarnya (gradien/bentuk).
///
/// Berbeda dari `PressableSurface` yang menyediakan `InkWell` sendiri, widget
/// ini hanya **mengamati** pointer lewat `Listener` sehingga ripple/fokus/aksi
/// milik `InkWell` di dalam anak tetap utuh. Cocok untuk tombol pil bergradien
/// dan tombol bulat onboarding yang seluruh permukaannya harus ikut mengecil.
///
/// `Listener` tidak ikut gesture arena, jadi tidak pernah mengambil alih tap
/// atau scroll dari anak. Saat Reduce Motion aktif, skala selalu 1 dan tidak
/// ada transformasi.
class PressScale extends StatefulWidget {
  const PressScale({
    required this.child,
    super.key,
    this.enabled = true,
    this.pressedScale = 0.97,
  });

  final Widget child;
  final bool enabled;

  /// Skala saat ditekan. 0,97 terasa "turun" tanpa mengubah layout akhir.
  final double pressedScale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!mounted || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MotionPolicy.reduceAnimations(context);
    final scale = widget.enabled && _pressed && !reduceMotion
        ? widget.pressedScale
        : 1.0;

    return Listener(
      onPointerDown: widget.enabled ? (_) => _setPressed(true) : null,
      onPointerUp: widget.enabled ? (_) => _setPressed(false) : null,
      onPointerCancel: widget.enabled ? (_) => _setPressed(false) : null,
      child: AnimatedScale(
        scale: scale,
        duration: MotionPolicy.duration(context, DesignTokens.animationPress),
        curve: MotionPolicy.curve(context),
        child: widget.child,
      ),
    );
  }
}
