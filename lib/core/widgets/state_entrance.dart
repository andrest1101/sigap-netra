import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../utils/motion_policy.dart';

/// Calm one-shot entrance for async state and screen content.
///
/// This is intentionally a mount animation, not a recurring animation: realtime
/// rebuilds keep the same StateEntrance element and do not replay the motion.
class StateEntrance extends StatelessWidget {
  const StateEntrance({required this.child, super.key, this.distance = 10});

  final Widget child;
  final double distance;

  @override
  Widget build(BuildContext context) {
    final duration = MotionPolicy.duration(
      context,
      DesignTokens.animationMedium,
    );
    if (duration == Duration.zero) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: MotionPolicy.curve(context),
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, distance * (1 - progress)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
