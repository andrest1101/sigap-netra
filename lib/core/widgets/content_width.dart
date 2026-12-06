import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Membatasi lebar konten ke [DesignTokens.maxContentWidth] dan memusatkannya.
///
/// Dipakai body tab akar (Validasi, Riwayat) dan layar anak (Pengaturan, Detail
/// perangkat, Kontrol, Detail riwayat, Log koneksi, Pasang Wi-Fi) agar di
/// tablet/landscape konten tetap satu kolom terbaca dan sejajar dengan header,
/// bukan melebar sampai tepi layar.
///
/// Widget ini meneruskan tinggi dari parent: bila parent membatasi tinggi
/// (body `Scaffold`), `Align` mengisi tinggi itu sehingga `ListView`,
/// `TabBarView`, atau `Column` ber-`Expanded` tetap mendapat constraint yang
/// valid. Bila parent tidak membatasi tinggi (mis. di dalam area bergulir),
/// widget mengikuti tinggi anaknya.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    required this.child,
    super.key,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: DesignTokens.maxContentWidth,
        ),
        child: child,
      ),
    );
  }
}
