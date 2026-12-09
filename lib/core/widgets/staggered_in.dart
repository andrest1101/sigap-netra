import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../utils/motion_policy.dart';

/// Membungkus setiap anak dengan [StaggeredIn] berurutan.
///
/// Dipakai layar yang punya banyak blok mandiri (kartu seksi, catatan, metrik)
/// tetapi sebelumnya hanya memakai satu entrance untuk seluruh body. [start]
/// memungkinkan lanjutan dari grup lain; [maxIndex] membatasi total jeda agar
/// daftar panjang tidak terasa lambat.
List<Widget> staggeredChildren(
  List<Widget> children, {
  int start = 0,
  int maxIndex = 6,
}) {
  return [
    for (var index = 0; index < children.length; index++)
      StaggeredIn(
        index: start + index,
        maxIndex: maxIndex,
        child: children[index],
      ),
  ];
}

/// Masuk bertahap (fade + naik sedikit) untuk kartu dalam satu kelompok.
///
/// [index] menentukan jeda relatif: item ke-0 langsung, item berikutnya
/// menyusul. Tidak memakai timer, jadi aman untuk widget test. Saat sistem
/// meminta kurangi animasi, anak langsung tampil tanpa transformasi.
class StaggeredIn extends StatelessWidget {
  const StaggeredIn({
    required this.child,
    super.key,
    this.index = 0,
    this.maxIndex = 6,
  });

  final Widget child;
  final int index;
  final int maxIndex;

  @override
  Widget build(BuildContext context) {
    if (MotionPolicy.reduceAnimations(context)) return child;

    final safeMax = maxIndex <= 0 ? 1 : maxIndex;
    final start = (index.clamp(0, safeMax) / (safeMax + 4)).clamp(0.0, 0.6);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: MotionPolicy.duration(context, DesignTokens.animationSlow),
      curve: Interval(start, 1, curve: MotionPolicy.emphasizedCurve(context)),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
