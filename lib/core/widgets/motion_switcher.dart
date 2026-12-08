import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../utils/motion_policy.dart';

/// Transisi halus untuk pergantian state **di dalam** satu layar.
///
/// Berbeda dari [StateEntrance] yang hanya berjalan sekali saat mount,
/// `MotionSwitcher` menganimasikan pergantian anak ketika `key` anak berubah:
/// loading → data, data → error, Daftar ↔ Statistik, dan sejenisnya.
///
/// Kontrak penting: beri anak sebuah `Key` yang mewakili **jenis state**, bukan
/// isi data. Dengan begitu pembaruan realtime pada state yang sama tidak
/// memutar ulang animasi (tidak ada kedipan saat snapshot Firestore masuk).
///
/// Saat sistem meminta Reduce Motion, anak langsung ditampilkan tanpa
/// transisi. Tidak ada timer, sehingga aman untuk widget test.
class MotionSwitcher extends StatelessWidget {
  const MotionSwitcher({required this.child, super.key, this.distance = 0.025});

  /// Anak ber-key. Key yang berubah memicu transisi.
  final Widget child;

  /// Jarak geser masuk sebagai fraksi tinggi anak (0.02 = 2%).
  final double distance;

  @override
  Widget build(BuildContext context) {
    final duration = MotionPolicy.duration(
      context,
      DesignTokens.animationMedium,
    );
    if (duration == Duration.zero) return child;

    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: MotionPolicy.curve(context),
      switchOutCurve: MotionPolicy.curve(context),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, distance),
              end: Offset.zero,
            ).animate(animation),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.99, end: 1).animate(animation),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
