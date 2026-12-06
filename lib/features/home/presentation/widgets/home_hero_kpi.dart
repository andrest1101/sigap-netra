import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/widgets/animated_number.dart';
import '../../../../core/widgets/aperture_backdrop.dart';
import '../../../../core/widgets/staggered_in.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../devices/domain/entities/device.dart';
import '../../../monitoring/domain/entities/detection.dart';
import '../../../monitoring/presentation/providers/monitoring_providers.dart';
import '../../../validation/presentation/providers/validation_providers.dart';

/// Hero salam v4: gradient indigo → lavender + ilustrasi kacamata.
///
/// Foto hanya dekorasi (`ExcludeSemantics`) — bukan bukti kamera/perangkat
/// sedang aktif. Tidak ada angka atau klaim status di kartu ini.
class WelcomeHeroCard extends StatelessWidget {
  const WelcomeHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(DesignTokens.radiusHero);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          colors: [
            BrandColors.heroGradientStart,
            BrandColors.heroGradientMid,
            BrandColors.heroGradientEnd,
          ],
          stops: [0, 0.55, 1],
          // Horizontal, bukan diagonal: mockup menaruh lavender terang tepat di
          // sisi kanan sehingga latar ilustrasi kacamata menyatu dengan kartu.
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: DesignTokens.softShadow,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: ApertureBackdrop(
                color: Colors.white,
                opacity: 0.14,
                wash: false,
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                // Gunakan proporsi, bukan lebar gambar minimum: pada
                // constraint sempit ukuran minimum gambar pernah menyisakan
                // lebar teks nyaris nol (teks turun satu karakter per baris).
                final compact = constraints.maxWidth < 360;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DesignTokens.spaceLg,
                    DesignTokens.spaceLg,
                    DesignTokens.spaceMd,
                    DesignTokens.spaceLg,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: compact ? 6 : 60,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.homeGreetingTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: DesignTokens.spaceXs),
                            Text(
                              l10n.homeGreetingBody,
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.92),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: DesignTokens.spaceXs),
                      Expanded(
                        flex: compact ? 4 : 40,
                        // Tanpa `Transform.scale`: skala 1,2 pada tablet
                        // memperlebar gambar melewati kolomnya dan menimpa
                        // teks di kiri. `BoxFit.contain` dalam kolom sendiri
                        // sudah membuat ilustrasi sebesar mungkin tanpa
                        // keluar batas.
                        child: ExcludeSemantics(
                          child: Image.asset(
                            kHeroGlassesAsset,
                            fit: BoxFit.contain,
                            alignment: Alignment.centerRight,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris tiga KPI: Total · Kecocokan · Menunggu.
///
/// "Total" dihitung dari sampel 100 pembacaan terbaru yang sudah dimuat
/// Beranda dan diberi caption jujur — bukan klaim total seluruh Firestore.
class HomeKpiRow extends ConsumerWidget {
  const HomeKpiRow({required this.devices, super.key});

  final List<Device> devices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final palette = StatusColors.of(context);
    final deviceId = devices.first.deviceId;
    final summary = ref.watch(validationSummaryProvider(deviceId)).value;
    final latest =
        ref
            .watch(latestDetectionsProvider((deviceId: deviceId, limit: 100)))
            .value ??
        const <Detection>[];

    final accuracy = summary?.accuracy;
    final accuracyText = accuracy == null
        ? '–'
        : '${(accuracy * 100).round()}%';
    final decidedCount = summary?.decided ?? 0;
    final pending = summary?.pending;

    final numberStyle = textTheme.headlineMedium?.copyWith(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: scheme.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DesignTokens.spacePage,
        DesignTokens.spaceLg,
        DesignTokens.spacePage,
        0,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: StaggeredIn(
                index: 0,
                child: _KpiCard(
                  icon: Icons.visibility_rounded,
                  iconColor: scheme.primary,
                  iconBackground: scheme.surfaceContainerLowest,
                  cardColor: scheme.secondaryContainer,
                  label: l10n.homeKpiTotal,
                  footer: l10n.homeKpiSample,
                  value: AnimatedNumber(
                    value: latest.length.toDouble(),
                    formatter: (v) => '${v.round()}',
                    style: numberStyle,
                  ),
                ),
              ),
            ),
            const SizedBox(width: DesignTokens.spaceSm),
            Expanded(
              child: StaggeredIn(
                index: 1,
                child: _KpiCard(
                  icon: Icons.verified_rounded,
                  iconColor: palette.ok.solid,
                  iconBackground: scheme.surfaceContainerLowest,
                  cardColor: palette.ok.container,
                  label: l10n.homeKpiAccuracy,
                  footer: accuracy == null
                      ? l10n.homeNoValidation
                      : l10n.homeAccuracyFromCount(decidedCount),
                  value: accuracy == null
                      ? Text(accuracyText, style: numberStyle)
                      : AnimatedNumber(
                          value: accuracy * 100,
                          formatter: (value) => '${value.round()}%',
                          style: numberStyle,
                        ),
                ),
              ),
            ),
            const SizedBox(width: DesignTokens.spaceSm),
            Expanded(
              child: StaggeredIn(
                index: 2,
                child: _KpiCard(
                  icon: Icons.schedule_rounded,
                  iconColor: palette.warn.solid,
                  iconBackground: scheme.surfaceContainerLowest,
                  cardColor: palette.warn.container,
                  label: l10n.homePendingLabel,
                  value: AnimatedNumber(
                    value: pending?.toDouble() ?? 0,
                    formatter: pending == null
                        ? (_) => '–'
                        : (v) => '${v.round()}',
                    style: numberStyle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu KPI ala mockup: badge ikon di kiri atas, label, angka besar, caption.
class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.cardColor,
    required this.label,
    required this.value,
    this.footer,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final Color cardColor;
  final String label;
  final Widget value;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spaceMd,
        vertical: DesignTokens.spaceMd,
      ),
      decoration: BoxDecoration(
        // Kartu pastel mockup: lavender / mint / peach, tanpa hairline agar
        // tidak terlihat seperti daftar.
        color: cardColor,
        borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: DesignTokens.kpiBadgeSize,
            height: DesignTokens.kpiBadgeSize,
            decoration: ShapeDecoration(
              color: iconBackground,
              shape: const CircleBorder(),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: DesignTokens.spaceSm),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: value,
          ),
          if (footer != null) ...[
            const SizedBox(height: 2),
            Text(
              footer!,
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontSize: 10,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
