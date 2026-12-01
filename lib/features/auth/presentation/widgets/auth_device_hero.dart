import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/design_tokens.dart';

/// Foto device pada hero layar masuk, dilebur ke latar tema.
///
/// Aset mockup memiliki latar lavender sendiri. Agar tidak terlihat sebagai
/// gambar tempel, tepi atas/bawah/kiri/kanan di-mask memakai gradien warna
/// `BrandColors.background` — hasilnya foto menyatu dengan aurora di
/// belakangnya, bukan kotak dengan sudut keras.
///
/// Dekoratif: `ExcludeSemantics` karena bukan bukti kamera aktif atau
/// perangkat sedang terhubung.
class AuthDeviceHero extends StatelessWidget {
  const AuthDeviceHero({super.key, this.aspectRatio = 16 / 9});

  /// Rasio bingkai foto (aset 1280×720).
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final background = BrandColors.background;
    // Warna latar aurora tepat di ketinggian hero (gradien halaman sangat
    // tipis, jadi satu nilai cukup) — dipakai sebagai warna tepi mask agar
    // foto melebur tanpa garis sambungan.
    final edge = Color.lerp(
      background,
      Theme.of(context).colorScheme.primary,
      0.05,
    )!;
    final transparent = edge.withValues(alpha: 0);

    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              kAuthDeviceHeroAsset,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
            ),
            // Tepi kiri/kanan melebur ke latar halaman.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [edge, transparent, transparent, edge],
                  stops: const [0, 0.13, 0.87, 1],
                ),
              ),
            ),
            // Tepi atas/bawah melebur ke latar halaman. Bagian atas dibuat
            // lebih lebar karena latar aset paling pekat di sana.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    edge,
                    transparent,
                    transparent,
                    edge.withValues(alpha: 0.72),
                    edge,
                  ],
                  stops: const [0, 0.17, 0.7, 0.89, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cip kecil kaca di sekitar hero untuk menambah kedalaman visual.
///
/// Dipakai hero auth sebagai penanda Wi-Fi/pembacaan; tetap dekoratif dan
/// tidak menyamar sebagai status perangkat nyata.
class AuthFloatingChip extends StatelessWidget {
  const AuthFloatingChip({required this.icon, super.key, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(DesignTokens.radiusThumbnail),
          border: Border.all(color: Colors.white.withValues(alpha: 0.85)),
          boxShadow: DesignTokens.softShadow,
        ),
        child: Icon(icon, size: size * 0.46, color: scheme.primary),
      ),
    );
  }
}
