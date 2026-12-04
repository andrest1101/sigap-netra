import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/time/now_provider.dart';
import '../../../../core/utils/motion_policy.dart';
import '../../../../core/utils/relative_time.dart';
import '../../../../core/widgets/animated_number.dart';
import '../../../../core/widgets/aperture_backdrop.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/failure_message.dart';
import '../../../../core/widgets/large_title_scaffold.dart';
import '../../../../core/widgets/logo_mark.dart';
import '../../../../core/widgets/pressable_surface.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/staggered_in.dart';
import '../../../../core/widgets/status_aura.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/thumbnail_tile.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../devices/domain/entities/device.dart';
import '../../devices/presentation/providers/devices_providers.dart';
import '../../devices/presentation/widgets/device_connectivity_display.dart';
import '../../media/presentation/providers/media_providers.dart';
import '../../monitoring/domain/entities/detection.dart';
import '../../monitoring/presentation/providers/monitoring_providers.dart';
import '../../settings/presentation/widgets/settings_avatar_button.dart';
import '../../settings/presentation/widgets/simulation_badge.dart';
import '../../validation/presentation/providers/validation_providers.dart';

/// Layar Beranda — identitas visual v4 (mockup SIGAP-NETRA).
///
/// Komposisi mengikuti mockup: header ungu tetap → kartu status perangkat →
/// hero salam + ilustrasi kacamata → tiga KPI → aktivitas terbaru → banner
/// status perangkat. Tidak ada query Firestore di file ini; semuanya lewat
/// provider.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final devices = ref.watch(myDevicesProvider);
    final textTheme = Theme.of(context).textTheme;

    return LargeTitleScaffold(
      title: l10n.homeTitle,
      gradientHeader: true,
      headerTitle: Text(
        l10n.homeTitle,
        style: textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: const [SimulationBadge(), SettingsAvatarButton()],
      body: devices.when(
        loading: () => const _HomeLoading(),
        error: (error, _) => ErrorView(
          message: _messageFor(context, error),
          // Stream mentah yang harus dibuat ulang. Meng-invalidate provider
          // turunan saja akan memakai kembali error/subscription lama.
          onRetry: () => ref.invalidate(rawDevicesProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return _NoDeviceState(l10n: l10n);
          }
          final device = list.first;
          final now = ref.watch(nowProvider)();
          // Tablet/landscape: konten tetap satu kolom yang terbaca, bukan
          // melebar sampai 1000 dp. Di ponsel batas ini tidak berpengaruh.
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: DesignTokens.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spacePage,
                      DesignTokens.spaceMd,
                      DesignTokens.spacePage,
                      0,
                    ),
                    child: StaggeredIn(
                      child: DeviceHeroCard(device: device, now: now),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spacePage,
                      DesignTokens.spaceLg,
                      DesignTokens.spacePage,
                      0,
                    ),
                    child: StaggeredIn(
                      index: 1,
                      child: const _WelcomeHeroCard(),
                    ),
                  ),
                  _HomeKpiRow(devices: list),
                  const _RecentActivitySection(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spacePage,
                      DesignTokens.spaceSection,
                      DesignTokens.spacePage,
                      0,
                    ),
                    child: StaggeredIn(
                      index: 3,
                      child: _DeviceStatusBanner(device: device, now: now),
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spaceXxl),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _messageFor(BuildContext context, Object error) =>
      _failureText(context, error);
}

/// Pesan error siap tampil untuk widget mana pun di file ini.
String _failureText(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  if (error is AppFailure) return failureMessage(error, l10n);
  return l10n.stateErrorBody;
}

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

/// Hero salam v4: gradient indigo → lavender + ilustrasi kacamata.
///
/// Foto hanya dekorasi (`ExcludeSemantics`) — bukan bukti kamera/perangkat
/// sedang aktif. Tidak ada angka atau klaim status di kartu ini.
class _WelcomeHeroCard extends StatelessWidget {
  const _WelcomeHeroCard();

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
                        child: ExcludeSemantics(
                          child: Transform.scale(
                            scale: 1.2,
                            alignment: Alignment.centerRight,
                            child: Image.asset(
                              kHeroGlassesAsset,
                              fit: BoxFit.contain,
                              alignment: Alignment.centerRight,
                            ),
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
class _HomeKpiRow extends ConsumerWidget {
  const _HomeKpiRow({required this.devices});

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

/// Lima pembacaan terbaru (semua status) + "Lihat semua" ke Riwayat.
///
/// Tiap baris memakai thumbnail kategori, judul jenis pembacaan, nilai, jam
/// dan label hari, lalu badge status validasi. Tap baris membuka detail.
class _RecentActivitySection extends ConsumerWidget {
  const _RecentActivitySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final deviceId = ref.watch(primaryDeviceIdProvider);
    final latest = deviceId == null
        ? null
        : ref.watch(latestDetectionsProvider((deviceId: deviceId, limit: 100)));
    final items = latest?.value?.take(5).toList() ?? const <Detection>[];
    final now = ref.watch(nowProvider)();
    final isLoading = latest != null && latest.isLoading && !latest.hasValue;
    final hasError = latest != null && latest.hasError && !latest.hasValue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l10n.homeRecentActivity,
          action: TextButton(
            onPressed: () => const HistoryPath().go(context),
            child: Text(l10n.commonSeeAll),
          ),
        ),
        if (isLoading)
          const _ActivitySkeleton()
        else if (hasError)
          _ActivityError(
            message: _failureText(context, latest.error!),
            onRetry: () => ref.invalidate(
              latestDetectionsProvider((deviceId: deviceId!, limit: 100)),
            ),
          )
        else if (items.isEmpty)
          _EmptyActivity(l10n: l10n)
        else
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.spacePage,
            ),
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      top: i == 0 ? 0 : DesignTokens.spaceSm,
                    ),
                    child: StaggeredIn(
                      index: i,
                      child: _ActivityRow(
                        detection: items[i],
                        now: now,
                        dayLabel: _dayLabel(items[i].createdAt, now, l10n),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  String _dayLabel(DateTime value, DateTime now, AppLocalizations l10n) {
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(value.year, value.month, value.day);
    if (day == today) return l10n.historyToday;
    if (day == today.subtract(const Duration(days: 1))) {
      return l10n.historyYesterday;
    }
    return RelativeTime.date(value);
  }
}

/// Skeleton tiga baris aktivitas saat stream pembacaan masih memuat.
class _ActivitySkeleton extends StatelessWidget {
  const _ActivitySkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: DesignTokens.spacePage),
      child: Column(
        children: [
          Skeleton.card(),
          SizedBox(height: DesignTokens.spaceSm),
          Skeleton.card(),
          SizedBox(height: DesignTokens.spaceSm),
          Skeleton.card(),
        ],
      ),
    );
  }
}

/// Baris error ringkas untuk aktivitas terbaru: pesan + aksi coba lagi.
class _ActivityError extends StatelessWidget {
  const _ActivityError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spacePage,
        vertical: DesignTokens.spaceSm,
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 20, color: colorScheme.error),
          const SizedBox(width: DesignTokens.spaceSm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
        ],
      ),
    );
  }
}

/// Empty khusus Beranda: ikon + ajakan ke tab Perangkat.
class _EmptyActivity extends StatelessWidget {
  const _EmptyActivity({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spacePage,
        vertical: DesignTokens.spaceMd,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: ShapeDecoration(
              color: colorScheme.surfaceContainerHigh,
              shape: const CircleBorder(),
            ),
            child: Icon(
              Icons.history_toggle_off_rounded,
              size: 20,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: DesignTokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeEmptyActivityTitle,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  l10n.homeEmptyActivityBody,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: DesignTokens.spaceSm),
          FilledButton.tonal(
            onPressed: () => const DevicesPath().go(context),
            child: Text(l10n.deviceConnectTitle),
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.detection,
    required this.now,
    required this.dayLabel,
  });

  final Detection detection;
  final DateTime now;
  final String dayLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isMoney = detection.type == DetectionType.money;
    final tone = switch (detection.validationStatus) {
      ValidationStatus.pending => AppStatusTone.warn,
      ValidationStatus.match => AppStatusTone.ok,
      ValidationStatus.mismatch => AppStatusTone.bad,
    };
    final statusLabel = switch (detection.validationStatus) {
      ValidationStatus.pending => l10n.statusPending,
      ValidationStatus.match => l10n.statusMatch,
      ValidationStatus.mismatch => l10n.statusMismatch,
    };

    final radius = BorderRadius.circular(DesignTokens.radiusCard);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: radius,
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: PressableSurface(
          borderRadius: radius,
          onTap: () => HistoryDetailPath(detection.id).push(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.spaceLg,
              vertical: DesignTokens.spaceMd,
            ),
            child: Row(
              children: [
                _ActivityThumb(detection: detection),
                const SizedBox(width: DesignTokens.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMoney
                            ? l10n.homeActivityMoneyTitle
                            : l10n.homeActivityTextTitle,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detection.displayLabel,
                        style: textTheme.labelMedium?.copyWith(
                          color:
                              detection.validationStatus ==
                                  ValidationStatus.mismatch
                              ? colorScheme.error
                              : colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: DesignTokens.spaceSm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      RelativeTime.timeOnly(detection.createdAt, l10n: l10n),
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      dayLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: DesignTokens.spaceSm),
                _StatusBadge(tone: tone, label: statusLabel),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Thumbnail 48 baris aktivitas: foto bila ada, ikon kategori bila tidak.
class _ActivityThumb extends ConsumerWidget {
  const _ActivityThumb({required this.detection});

  final Detection detection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMoney = detection.type == DetectionType.money;
    final placeholderIcon = isMoney
        ? Icons.payments_rounded
        : Icons.document_scanner_rounded;
    final id = detection.thumbnailId;
    if (id == null || id.isEmpty) {
      return ThumbnailTile.unavailable(
        size: 48,
        semanticsLabel: detection.displayLabel,
        icon: placeholderIcon,
      );
    }
    final async = ref.watch(
      thumbnailProvider(
        ThumbnailQuery(deviceId: detection.deviceId, thumbnailId: id),
      ),
    );
    return async.when(
      loading: () => const ThumbnailTile.loading(size: 48),
      error: (_, _) => ThumbnailTile.unavailable(
        size: 48,
        semanticsLabel: detection.displayLabel,
        icon: placeholderIcon,
      ),
      data: (thumbnail) {
        final bytes = thumbnail?.imageBytes;
        if (bytes == null || bytes.isEmpty) {
          return ThumbnailTile.unavailable(
            size: 48,
            semanticsLabel: detection.displayLabel,
            icon: placeholderIcon,
          );
        }
        return ThumbnailTile.image(
          imageBytes: bytes,
          size: 48,
          semanticsLabel: detection.displayLabel,
          heroTag: 'detection-${detection.id}',
        );
      },
    );
  }
}

/// Badge status bulat 24 dp: ikon saja, makna dibawa label semantik.
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.tone, required this.label});

  final AppStatusTone tone;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = StatusColors.of(context);
    final status = switch (tone) {
      AppStatusTone.ok => palette.ok,
      AppStatusTone.bad => palette.bad,
      AppStatusTone.warn => palette.warn,
      AppStatusTone.neutral => palette.neutral,
      AppStatusTone.info => palette.neutral,
    };
    final icon = switch (tone) {
      AppStatusTone.ok => Icons.check_rounded,
      AppStatusTone.bad => Icons.close_rounded,
      AppStatusTone.warn => Icons.schedule_rounded,
      AppStatusTone.neutral => Icons.remove_rounded,
      AppStatusTone.info => Icons.info_outline_rounded,
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        width: DesignTokens.activityBadgeSize,
        height: DesignTokens.activityBadgeSize,
        decoration: ShapeDecoration(
          color: status.container,
          shape: const CircleBorder(),
        ),
        child: Icon(icon, size: 15, color: status.content),
      ),
    );
  }
}

/// Banner status perangkat di bawah aktivitas (mockup: "Perangkat berjalan
/// normal" + waktu terakhir aktif). Warna mengikuti konektivitas nyata, bukan
/// klaim "normal" yang selalu benar.
class _DeviceStatusBanner extends StatelessWidget {
  const _DeviceStatusBanner({required this.device, required this.now});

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

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(DesignTokens.spacePage),
      child: Column(
        children: [
          Skeleton.card(),
          SizedBox(height: DesignTokens.spaceMd),
          Skeleton.line(),
          SizedBox(height: DesignTokens.spaceSm),
          Skeleton.line(),
        ],
      ),
    );
  }
}

class _NoDeviceState extends StatelessWidget {
  const _NoDeviceState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(DesignTokens.spacePage),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(DesignTokens.spacePage),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(DesignTokens.radiusHero),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Column(
              children: [
                Text(
                  l10n.homeNoDeviceHeroTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: DesignTokens.spaceSm),
                Text(
                  l10n.homeNoDeviceHeroBody,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          EmptyView(
            title: l10n.homeNoDevicesTitle,
            message: l10n.homeNoDevicesBody,
            icon: Icons.devices_other_outlined,
            action: FilledButton.icon(
              onPressed: () => const DevicesPath().go(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.deviceAdd),
            ),
          ),
        ],
      ),
    );
  }
}
