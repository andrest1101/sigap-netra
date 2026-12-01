import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/logo_mark.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'auth_device_hero.dart';

/// Kepala layar masuk: lockup merek, foto device, dan kartu tiga janji produk.
///
/// Foto device sengaja dilebur ke latar aurora lewat [AuthDeviceHero] agar
/// menyatu dengan tema, bukan terlihat sebagai gambar tempel. Tiga poin nilai
/// tetap muncul sebelum form — pola "nilai dulu, kredensial kemudian".
class LoginHero extends StatelessWidget {
  const LoginHero({super.key, this.compact = false});

  /// Varian ringkas untuk layar pendek / teks besar. Foto dan jarak mengecil
  /// agar CTA serta tautan daftar tetap dapat dicapai tanpa gulir panjang.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Semantics(
          header: true,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LogoMark(size: compact ? 30 : 36),
                  const SizedBox(width: DesignTokens.spaceSm),
                  Flexible(
                    child: Text(
                      l10n.appTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (compact
                                  ? textTheme.titleLarge
                                  : textTheme.headlineSmall)
                              ?.copyWith(
                                letterSpacing: DesignTokens.letterSpacingBrand,
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: compact ? DesignTokens.spaceXs : DesignTokens.spaceSm,
              ),
              Text(
                l10n.loginWelcomeSubtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? DesignTokens.spaceSm : DesignTokens.spaceMd),
        AuthDeviceHero(
          // Mockup memakai foto lebar; varian ringkas sedikit lebih pendek
          // agar form tetap terlihat pada ponsel 640 dp.
          aspectRatio: compact ? 16 / 7.4 : 16 / 8.6,
        ),
        SizedBox(height: compact ? DesignTokens.spaceSm : DesignTokens.spaceMd),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? DesignTokens.spaceMd : DesignTokens.spaceLg,
            vertical: compact ? DesignTokens.spaceSm : DesignTokens.spaceMd,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLowest.withValues(alpha: 0.86),
            borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
            border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
            boxShadow: DesignTokens.softShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _HeroPoint(
                icon: Icons.payments_rounded,
                text: l10n.loginHeroPointMoney,
                compact: compact,
              ),
              SizedBox(
                height: compact ? DesignTokens.spaceXs : DesignTokens.spaceSm,
              ),
              _HeroPoint(
                icon: Icons.fact_check_rounded,
                text: l10n.loginHeroPointValidate,
                compact: compact,
              ),
              SizedBox(
                height: compact ? DesignTokens.spaceXs : DesignTokens.spaceSm,
              ),
              _HeroPoint(
                icon: Icons.privacy_tip_outlined,
                text: l10n.loginHeroPointPrivate,
                compact: compact,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroPoint extends StatelessWidget {
  const _HeroPoint({
    required this.icon,
    required this.text,
    required this.compact,
  });

  final IconData icon;
  final String text;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final iconPadding = compact ? DesignTokens.spaceXs : DesignTokens.spaceSm;
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(iconPadding),
          decoration: ShapeDecoration(
            color: colorScheme.primaryContainer,
            shape: const CircleBorder(),
          ),
          child: Icon(
            icon,
            size: compact ? 14 : 16,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        SizedBox(width: compact ? DesignTokens.spaceSm : DesignTokens.spaceMd),
        Expanded(
          child: Text(
            text,
            style: compact ? textTheme.bodySmall : textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

/// Pembatas "atau" dengan dua garis — dipakai antara tombol utama dan
/// tombol alternatif (Google, tamu).
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceMd),
          child: Text(
            l10n.loginOrDivider,
            style: textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
