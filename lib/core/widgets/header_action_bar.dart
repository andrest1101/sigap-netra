import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Lingkungan aksi untuk header gradient v4 (empat tab akar).
///
/// Header tab akar berlatar violet pekat ([BrandColors.headerViolet]). Ikon
/// bawaan tema (`onSurfaceVariant`) di atas latar itu hanya punya kontras
/// ≈1,2:1, sehingga tombol refresh dan menu overflow nyaris tidak terlihat
/// (WCAG 1.4.11 menuntut minimal 3:1 untuk komponen antarmuka). Widget ini
/// menetapkan `IconButtonTheme` putih untuk **seluruh** aksi di header, jadi
/// aksi baru otomatis mengikuti aturan yang sama tanpa perlu mengingat
/// `color:` di setiap pemanggil.
///
/// Catatan penting: `IconButtonTheme` lokal **menggantikan** tema global
/// (`IconButtonTheme.of` tidak menggabungkan), bukan menimpanya. Karena itu
/// target sentuh 48 dp wajib ditulis ulang di sini; tanpa itu tombol kembali ke
/// ukuran bawaan Material dan melanggar audit U6.
class HeaderActionBar extends StatelessWidget {
  const HeaderActionBar({required this.actions, super.key});

  /// Aksi header dari pemanggil, urut kiri ke kanan. Avatar Pengaturan
  /// senantiasa menjadi anak terakhir (paling kanan) di semua tab akar.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            DesignTokens.minTouchTarget,
            DesignTokens.minTouchTarget,
          ),
          foregroundColor: Colors.white,
        ),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: actions),
    );
  }
}
