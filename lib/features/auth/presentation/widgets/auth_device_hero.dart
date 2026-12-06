import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/design_tokens.dart';

/// Foto device pada hero layar masuk, dilebur ke latar tema.
///
/// Aset mockup memiliki latar lavender sendiri. Agar tidak terlihat sebagai
/// gambar tempel, seluruh tepi di-fade ke transparan memakai dua `ShaderMask`
/// (`dstIn`) — horizontal dan vertikal. Berbeda dari lapisan warna solid,
/// alpha-fade memperlihatkan latar aurora yang sebenarnya di belakang foto,
/// sehingga tidak ada garis sambungan meski gradien halaman berubah.
///
/// Dekoratif: `ExcludeSemantics` karena bukan bukti kamera aktif atau
/// perangkat sedang terhubung.
class AuthDeviceHero extends StatelessWidget {
  const AuthDeviceHero({super.key, this.aspectRatio = 16 / 9});

  /// Rasio bingkai foto (aset 1280×720).
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ClipRRect(
          // Sudut membulat cadangan: bila fade tepi tidak menutup sempurna
          // pada rasio ekstrem, bingkai tetap terbaca sebagai kartu lembut,
          // bukan kotak dengan sudut keras.
          borderRadius: BorderRadius.circular(DesignTokens.radiusHero),
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.white,
                Colors.white,
                Colors.transparent,
              ],
              // Bagian atas lebih lebar: latar aset paling pekat di sana.
              stops: [0, 0.2, 0.8, 1],
            ).createShader(rect),
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.transparent,
                  Colors.white,
                  Colors.white,
                  Colors.transparent,
                ],
                stops: [0, 0.12, 0.88, 1],
              ).createShader(rect),
              child: Image.asset(
                kAuthDeviceHeroAsset,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
              ),
            ),
          ),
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
