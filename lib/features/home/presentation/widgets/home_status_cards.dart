import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/utils/motion_policy.dart';
import '../../../../core/utils/relative_time.dart';
import '../../../../core/widgets/logo_mark.dart';
import '../../../../core/widgets/pressable_surface.dart';
import '../../../../core/widgets/status_aura.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../devices/domain/entities/device.dart';
import '../../../devices/presentation/widgets/device_connectivity_display.dart';

/// Kartu status ringkas ala mockup.
///
/// Satu baris: titik status + label koneksi + nama perangkat, baterai, dan
/// ikon Wi-Fi. Tidak ada strip tiga sel atau tombol aksi di kartu ini —
/// aksi kontrol ada di tab Perangkat agar Beranda tetap ringkas.
class DeviceHeroCard extends ConsumerWidget {
  const DeviceHeroCard({required this.device, required this.now, super.key});

  final Device device;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = StatusColors.of(context);
    final pill = device.connectivity.toPillData(l10n);
    final isOnline = device.connectivity == DeviceConnectivity.online;
    final statusColor = switch (pill.tone) {
      AppStatusTone.ok => palette.ok.solid,
      AppStatusTone.bad => palette.bad.solid,
      AppStatusTone.warn => palette.warn.solid,
      AppStatusTone.neutral => palette.neutral.solid,
      AppStatusTone.info => colorScheme.tertiary,
    };
    final statusTitle = switch (device.connectivity) {
      DeviceConnectivity.online => l10n.homeDeviceConnected,
      DeviceConnectivity.offline => l10n.homeDeviceDisconnected,
      DeviceConnectivity.unknown => l10n.homeDeviceUnknown,
    };

    final radius = BorderRadius.circular(DesignTokens.radiusCard);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: radius,
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: DesignTokens.softShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: PressableSurface(
          borderRadius: radius,
          onTap: () => DeviceDetailPath(device.deviceId).push(context),
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Stack(
                      children: [
                        StatusAura(
                          color: statusColor,
                          enabled: isOnline,
                          child: const LogoMark(size: 44),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: ExcludeSemantics(
                            child: StatusDot(tone: pill.tone, size: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: DesignTokens.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statusTitle,
                            style: textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            device.name,
                            style: textTheme.titleLarge?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spaceSm),
                    _BatteryPill(batteryPct: device.batteryPct),
                    const SizedBox(width: DesignTokens.spaceSm),
                    Icon(
                      isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                      size: 22,
                      color: statusColor,
                    ),
                  ],
                ),
                if (!isOnline) ...[
                  const SizedBox(height: DesignTokens.spaceMd),
                  _OfflineSteps(l10n: l10n),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pil baterai ringkas: ikon + persen, atau "–" bila sensor tidak ada.
class _BatteryPill extends StatelessWidget {
  const _BatteryPill({required this.batteryPct});

  final int? batteryPct;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = StatusColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final battery = batteryPct;
    final color = battery == null
        ? palette.neutral.solid
        : battery <= 20
        ? palette.bad.solid
        : palette.ok.solid;
    final icon = battery == null
        ? Icons.battery_unknown_rounded
        : battery <= 20
        ? Icons.battery_2_bar_rounded
        : Icons.battery_5_bar_rounded;

    return Semantics(
      label: battery == null
          ? AppLocalizations.of(context).homeBatteryUnavailable
          : '${AppLocalizations.of(context).homeBatteryLabel} $battery%',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.spaceSm,
          vertical: DesignTokens.spaceXs,
        ),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(DesignTokens.radiusBadge),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 2),
            Text(
              battery == null ? '–' : '$battery%',
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Panel 3 langkah ringkas saat perangkat offline.
class _OfflineSteps extends StatelessWidget {
  const _OfflineSteps({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final steps = [
      l10n.homeOfflineStepOne,
      l10n.homeOfflineStepTwo,
      l10n.homeOfflineStepThree,
    ];

    return Container(
      padding: const EdgeInsets.all(DesignTokens.spaceMd),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.homeOfflineSetupTitle,
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: DesignTokens.spaceSm),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${i + 1}. ',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  Expanded(
                    child: Text(
                      steps[i],
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Banner status perangkat di bawah aktivitas (mockup: "Perangkat berjalan
/// normal" + waktu terakhir aktif). Warna mengikuti konektivitas nyata, bukan
/// klaim "normal" yang selalu benar.
class DeviceStatusBanner extends StatelessWidget {
  const DeviceStatusBanner({
    required this.device,
    required this.now,
    super.key,
  });

  final Device device;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final palette = StatusColors.of(context);
    final online = device.connectivity == DeviceConnectivity.online;
    final unknown = device.connectivity == DeviceConnectivity.unknown;
    final colors = unknown
        ? const [BrandColors.headerViolet, BrandColors.headerVioletLight]
        : online
        ? const [BrandColors.headerViolet, BrandColors.headerVioletLight]
        : [palette.bad.solid, const Color(0xFFB3455A)];
    final title = unknown
        ? l10n.homeDeviceUnknown
        : online
        ? l10n.homeStatusBannerOnline
        : l10n.homeStatusBannerOffline;
    final radius = BorderRadius.circular(DesignTokens.radiusCard);

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: DesignTokens.softShadow,
        ),
        child: PressableSurface(
          borderRadius: radius,
          onTap: () => DeviceDetailPath(device.deviceId).push(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.spaceLg,
              vertical: DesignTokens.spaceMd,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: ShapeDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: const CircleBorder(),
                  ),
                  child: const Icon(
                    Icons.bar_chart_rounded,
                    size: 19,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: DesignTokens.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedSwitcher(
                        duration: MotionPolicy.duration(
                          context,
                          DesignTokens.animationFast,
                        ),
                        switchInCurve: MotionPolicy.curve(context),
                        switchOutCurve: MotionPolicy.curve(context),
                        child: Text(
                          title,
                          key: ValueKey(title),
                          style: textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        l10n.homeLastActiveBanner(
                          RelativeTime.format(device.lastSeen, now, l10n: l10n),
                        ),
                        style: textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.86),
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: DesignTokens.spaceSm),
                Container(
                  width: 28,
                  height: 28,
                  decoration: ShapeDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: const CircleBorder(),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
