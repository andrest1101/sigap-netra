import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../utils/motion_policy.dart';

/// Notice opsional yang muncul/hilang dengan halus, tanpa menggeser konten
/// secara mendadak.
///
/// Dipakai banner cache/offline dan pesan sejenis: tinggi dianimasikan
/// (`SizeTransition` + `AnimatedSize`) dan isinya memudar. Saat sistem meminta
/// Reduce Motion, notice langsung tampil/hilang.
///
/// Kontrak: [child] sebaiknya punya `Key` yang mewakili jenis notice agar
/// pergantian antar-notice juga dianimasikan. Null berarti tidak ada notice.
class AnimatedNotice extends StatelessWidget {
  const AnimatedNotice({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final duration = MotionPolicy.duration(
      context,
      DesignTokens.animationMedium,
    );
    if (duration == Duration.zero) {
      return child ?? const SizedBox.shrink();
    }

    return AnimatedSize(
      duration: duration,
      curve: MotionPolicy.curve(context),
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: MotionPolicy.curve(context),
        switchOutCurve: MotionPolicy.curve(context),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SizeTransition(
            sizeFactor: animation,
            axisAlignment: -1,
            child: child,
          ),
        ),
        child:
            child ?? const SizedBox(key: ValueKey('notice-empty'), height: 0),
      ),
    );
  }
}
