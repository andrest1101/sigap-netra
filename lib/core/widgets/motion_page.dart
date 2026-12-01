import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/design_tokens.dart';
import '../utils/motion_policy.dart';

/// Shared subtle page transition for pushed routes.
///
/// The 8dp vertical travel is intentionally restrained: it communicates
/// forward navigation without making data-heavy screens feel theatrical.
CustomTransitionPage<T> motionPage<T>({
  required LocalKey key,
  required Widget child,
  required BuildContext context,
  Duration duration = DesignTokens.animationMedium,
}) {
  final motionDuration = MotionPolicy.duration(context, duration);
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: motionDuration,
    reverseTransitionDuration: motionDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: MotionPolicy.curve(context),
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
