import 'package:flutter/material.dart';

/// Token desain numerik, warna brand, dan durasi.
///
/// Nilai diambil dari `ui_spec.md` v3.1 (identitas visual SIGAP-NETRA).
/// Ubah token di satu tempat; jangan menulis angka spasi, radius, atau warna
/// brand secara harfiah di widget.
abstract final class DesignTokens {
  // Skala spasi: kelipatan 4, padding halaman 20, antar-seksi 24.
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spacePage = 20;
  static const double spaceSection = 24;
  static const double spaceXl = 24;
  static const double spaceXxl = 32;

  // Radius v3: hero 28, kartu 20, thumbnail 14, input 14, sheet atas 28.
  // Tombol utama dan chip memakai bentuk pil (stadium) lewat `StadiumBorder`;
  // bentuk itu bukan angka radius, jadi tidak ada token khusus untuknya.
  static const double radiusBadge = 8;
  static const double radiusButton = 12;
  static const double radiusThumbnail = 14;
  static const double radiusInput = 14;
  static const double radiusCard = 20;
  static const double radiusSheet = 28;
  static const double radiusHero = 28;

  // Ukuran target sentuh minimum (accessibility).
  static const double minTouchTarget = 48;

  // Ukuran avatar/status.
  static const double statusPillHeight = 32;
  static const double deviceAvatarSize = 56;
  static const double thumbnailSize = 56;
  static const double lensRingStroke = 10;

  // Lebar maksimum konten agar tetap terbaca di tablet.
  static const double maxContentWidth = 640;

  // Tipografi v3: ukuran label bacaan + letter-spacing.
  //
  // Label hasil bacaan (uang/OCR) tampil besar di kartu Validasi dan judul
  // Detail riwayat — satu ukuran agar konsisten. Letter-spacing untuk label
  // kecil kapital dan judul brand.
  static const double displayLabelSize = 24;
  static const int displayLabelMaxLines = 4;
  static const double letterSpacingLabel = 1.2;
  static const double letterSpacingBrand = 2;

  // Durasi animasi v3: 200-300 ms, `Curves.easeOutCubic`.
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 250);
  static const Duration animationSlow = Duration(milliseconds: 300);

  /// Umpan balik tekan lebih singkat dari transisi state: jari harus
  /// langsung melihat respons, bukan menunggu animasi selesai.
  static const Duration animationPress = Duration(milliseconds: 160);

  /// Kurva gerak standar v3.
  static const Curve motionCurve = Curves.easeOutCubic;

  /// Kurva masuk yang lebih tegas (Material 3 emphasized decelerate).
  ///
  /// Dipakai transisi halaman, perpindahan tab, dan entrance kartu supaya
  /// gerak terasa "mendarat" alih-alih berhenti mendadak. Tidak dipakai untuk
  /// perubahan state kecil yang harus tetap tenang.
  static const Curve motionCurveEmphasized = Cubic(0.2, 0, 0, 1);

  // v3.1 — tekstur ringan agar kartu ringkasan tidak terasa datar.
  //
  // Soft shadow hanya untuk kartu ringkasan (hero, KPI/bento, tren). Kartu
  // seksi dan baris daftar tetap memakai tonal + hairline supaya hierarki
  // "ringkasan vs daftar" tetap terbaca dan tidak semua elemen melayang.
  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x0F4A47D6), // Netra Indigo 6%.
      blurRadius: 24,
      offset: Offset(0, 8),
      spreadRadius: -4,
    ),
  ];

  /// Opasitas garis motif lensa di latar Beranda.
  static const double apertureOpacity = 0.12;

  /// Tinggi mini-grafik tren di kartu ringkasan.
  static const double trendHeight = 52;

  /// Jeda relatif antar-item saat masuk (staggered entrance).
  static const double staggerStep = 0.08;

  /// Badge ikon KPI: lingkaran 40 dp dengan latar bernada (bukan ikon 14 dp
  /// yang tenggelam di label). Diambil dari komposisi kartu ringkasan mockup,
  /// tapi tetap memakai bahasa lensa SIGAP-NETRA.
  static const double kpiBadgeSize = 40;

  /// Ukuran badge status pada baris aktivitas Beranda (lingkaran ikon).
  static const double activityBadgeSize = 24;
}

/// Warna brand SIGAP-NETRA (identitas visual v3).
///
/// Satu-satunya tempat seed warna brand berada; mengganti identitas warna =
/// mengubah konstanta ini. Jangan memakai warna mentah di widget.
abstract final class BrandColors {
  /// Netra Indigo — warna utama. Dipakai sebagai seed `ColorScheme.fromSeed`.
  static const Color seed = Color(0xFF4A47D6);

  /// Lensa Amber — aksen, dipakai sebagai `tertiary`.
  static const Color accent = Color(0xFFF5A524);

  /// Latar aplikasi (terang-saja, keputusan produk 2026-10-18).
  /// Lavender lembut mengikuti mockup v3.2 — bukan putih keabu-abuan.
  static const Color background = Color(0xFFF3F1FC);

  /// Sapuan gradient salam: sangat lembut, hanya di latar banner Beranda.
  static const Color welcomeGradientStart = Color(0xFFEDE9FF);
  static const Color welcomeGradientEnd = Color(0xFFFAF8FF);

  /// Ungu header v4 — diambil dari mockup yang disetujui owner.
  ///
  /// Mockup memakai indigo kebiruan (`#4E52E6`), bukan violet murni; nilai
  /// ini disampel langsung dari `assets/ui_refactor/refactor_modern_UIUX.png`.
  static const Color headerViolet = Color(0xFF3337D6);
  static const Color headerVioletLight = Color(0xFF5558E8);

  /// Gradient kartu salam Beranda: indigo pekat di kiri, lavender terang di
  /// kanan (sampel mockup) supaya ilustrasi kacamata menyatu dengan latar.
  static const Color heroGradientStart = Color(0xFF3438D7);
  static const Color heroGradientMid = Color(0xFF5559E9);
  static const Color heroGradientEnd = Color(0xFFAFB4FC);
}
