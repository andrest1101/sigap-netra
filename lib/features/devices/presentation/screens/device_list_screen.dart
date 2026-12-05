import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/time/now_provider.dart';
import '../../../../core/utils/relative_time.dart';
import '../../../../core/widgets/battery_ring.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/failure_message.dart';
import '../../../../core/widgets/large_title_scaffold.dart';
import '../../../../core/widgets/pressable_surface.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/staggered_in.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../commands/domain/entities/device_command.dart';
import '../../../commands/presentation/command_actions.dart';
import '../../../commands/presentation/providers/commands_providers.dart';
import '../../../commands/presentation/widgets/command_presentation.dart';
import '../../../events/domain/entities/device_event.dart';
import '../../../events/presentation/providers/events_providers.dart';
import '../../../events/presentation/widgets/event_presentation.dart';
import '../../../settings/presentation/widgets/settings_avatar_button.dart';
import '../../../settings/presentation/widgets/simulation_badge.dart';
import '../../domain/entities/device.dart';
import '../providers/devices_providers.dart';
import '../widgets/device_connectivity_display.dart';

/// Tab Perangkat — identitas visual v4 (mockup SIGAP-NETRA).
///
/// Komposisi: kartu status perangkat → aksi cepat 2×2 → volume → dua kartu
/// aktivitas. Semua tombol benar-benar menjalankan aksi (perintah atau route),
/// bukan pintasan palsu. Struktur & data Firestore tetap sama seperti v3.
class DeviceListScreen extends ConsumerWidget {
  const DeviceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final devices = ref.watch(myDevicesProvider);
    final now = ref.watch(nowProvider)();

    return LargeTitleScaffold(
      title: l10n.devicesTitle,
      tagline: l10n.devicesHeaderSubtitle,
      gradientHeader: true,
      actions: [
        const SimulationBadge(),
        IconButton(
          onPressed: () => ref.invalidate(rawDevicesProvider),
          icon: const Icon(Icons.refresh_rounded),
          tooltip: l10n.commonRefresh,
        ),
        const SettingsAvatarButton(onGradient: true),
      ],
      body: devices.when(
        loading: () => const _DevicesLoading(),
        error: (error, _) => ErrorView(
          message: error is AppFailure ? failureMessage(error, l10n) : null,
          onRetry: () => ref.invalidate(rawDevicesProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            // Tanpa aksi "Tambah": alur klaim perangkat belum ada di app
            // (P2). Tombol lama mengarah ke Validasi yang juga kosong —
            // menyesatkan, jadi dihapus sampai alur klaim diputuskan.
            return EmptyView(
              title: l10n.devicesEmptyTitle,
              message: l10n.devicesEmptyBody,
              icon: Icons.devices_other_outlined,
            );
          }
          final device = list.first;
          // Sama seperti Beranda: konten dibatasi agar tablet/landscape tidak
          // memanjangkan kartu sampai sulit dibaca.
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: DesignTokens.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (list.length > 1)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        DesignTokens.spacePage,
                        DesignTokens.spaceSm,
                        DesignTokens.spacePage,
                        0,
                      ),
                      child: _MultiDeviceNote(count: list.length),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spacePage,
                      DesignTokens.spaceMd,
                      DesignTokens.spacePage,
                      0,
                    ),
                    child: StaggeredIn(
                      child: _DeviceHeroCard(device: device, now: now),
                    ),
                  ),
                  StaggeredIn(
                    index: 1,
                    child: _QuickActionsCard(device: device),
                  ),
                  StaggeredIn(index: 2, child: _VolumeCard(device: device)),
                  _ActivityTimeline(deviceId: device.deviceId),
                  const SizedBox(height: DesignTokens.spaceXxl),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Kartu status perangkat: permukaan melayang ala kartu status Beranda.
///
/// Baris atas = status + koneksi Wi-Fi, baris bawah = identitas + terakhir
/// aktif + `BatteryRing` 56 yang sama dengan widget bersama Beranda.
/// Seluruh kartu adalah satu pintu ke Detail (push agar bisa kembali).
class _DeviceHeroCard extends StatelessWidget {
  const _DeviceHeroCard({required this.device, required this.now});

  final Device device;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = StatusColors.of(context);
    final pill = device.connectivity.toPillData(l10n);
    final online = device.connectivity == DeviceConnectivity.online;
    final statusColor = switch (pill.tone) {
      AppStatusTone.ok => palette.ok.solid,
      AppStatusTone.bad => palette.bad.solid,
      AppStatusTone.warn => palette.warn.solid,
      AppStatusTone.neutral => palette.neutral.solid,
      AppStatusTone.info => scheme.tertiary,
    };
    final meta = [
      if (device.model != null) l10n.deviceModelShort(device.model!),
      if (device.firmwareVersion != null)
        l10n.deviceFirmwareShort(device.firmwareVersion!),
    ].join(' · ');
    final radius = BorderRadius.circular(DesignTokens.radiusHero);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: radius,
        border: Border.all(color: scheme.outlineVariant),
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
                    StatusDot(tone: pill.tone, size: 10),
                    const SizedBox(width: DesignTokens.spaceSm),
                    Expanded(
                      child: Text(
                        pill.label,
                        style: textTheme.labelLarge?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spaceSm),
                    Icon(
                      online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                      size: 20,
                      color: statusColor,
                    ),
                  ],
                ),
                const SizedBox(height: DesignTokens.spaceSm),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            device.name,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: DesignTokens.spaceXs),
                          Text(
                            '${l10n.deviceLastSeenLabel}: ${RelativeTime.format(device.lastSeen, now, l10n: l10n)}',
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (meta.isNotEmpty) ...[
                            const SizedBox(height: DesignTokens.spaceXs),
                            Text(
                              meta,
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spaceMd),
                    // Widget bersama yang sama dengan Beranda (56, tanpa
                    // caption) supaya proporsinya identik di kedua tab.
                    BatteryRing(batteryPct: device.batteryPct),
                    const SizedBox(width: DesignTokens.spaceSm),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Catatan jujur saat akun punya lebih dari satu perangkat.
///
/// Tab ini sengaja menampilkan satu perangkat utama (seluruh aplikasi
/// mengasumsikan satu kacamata aktif); catatan ini menjelaskan sisanya agar
/// tidak terkesan perangkat lain hilang.
class _MultiDeviceNote extends StatelessWidget {
  const _MultiDeviceNote({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spaceMd,
        vertical: DesignTokens.spaceSm,
      ),
      decoration: ShapeDecoration(
        color: colorScheme.secondaryContainer,
        shape: const StadiumBorder(),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: DesignTokens.spaceSm),
          Expanded(
            child: Text(
              l10n.devicesMultipleNote(count),
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Aksi cepat 2×2: empat jalur yang benar-benar berfungsi.
///
/// Sinkron/Ucapkan/Mulai ulang memakai [command_actions.dart] (snackbar,
/// konfirmasi, dan payload identik dengan layar Kontrol jarak jauh). QR Wi-Fi
/// membuka layar provisi. Perintah tetap boleh dikirim saat alat offline.
class _QuickActionsCard extends ConsumerWidget {
  const _QuickActionsCard({required this.device});

  final Device device;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final deviceId = device.deviceId;
    final online = device.connectivity == DeviceConnectivity.online;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.commandsQuickActions),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.spacePage,
          ),
          child: Container(
            padding: const EdgeInsets.all(DesignTokens.spaceLg),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tileWidth =
                    (constraints.maxWidth - DesignTokens.spaceMd) / 2;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: DesignTokens.spaceMd,
                      runSpacing: DesignTokens.spaceMd,
                      children: [
                        SizedBox(
                          width: tileWidth,
                          child: _QuickActionTile(
                            icon: Icons.sync_rounded,
                            label: l10n.commandsSyncNow,
                            subtitle: l10n.commandsSyncNowBody,
                            background: scheme.primaryContainer,
                            foreground: scheme.onPrimaryContainer,
                            onTap: () => sendCommandAction(
                              context,
                              ref,
                              deviceId: deviceId,
                              type: CommandType.syncNow,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: tileWidth,
                          child: _QuickActionTile(
                            icon: Icons.qr_code_rounded,
                            label: l10n.deviceShowQr,
                            subtitle: l10n.deviceQrActionBody,
                            // tone primer yang sejuk, selaras dengan Sinkronkan;
                            // tertiaryContainer dari seed memudar ke pink dan
                            // membuat tile QR terkesan seperti status error.
                            background: scheme.primaryContainer,
                            foreground: scheme.onPrimaryContainer,
                            onTap: () => DeviceWifiPath(deviceId).push(context),
                          ),
                        ),
                        SizedBox(
                          width: tileWidth,
                          child: _QuickActionTile(
                            icon: Icons.record_voice_over_rounded,
                            label: l10n.commandsSpeakText,
                            subtitle: l10n.commandsSpeakTextBody,
                            background: scheme.secondaryContainer,
                            foreground: scheme.onSecondaryContainer,
                            onTap: () => sendSpeakTextAction(
                              context,
                              ref,
                              deviceId: deviceId,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: tileWidth,
                          child: _QuickActionTile(
                            icon: Icons.restart_alt_rounded,
                            label: l10n.commandsRestart,
                            subtitle: l10n.commandsRestartBody,
                            background: scheme.surfaceContainerHigh,
                            foreground: scheme.onSurfaceVariant,
                            onTap: () => sendRestartAction(
                              context,
                              ref,
                              deviceId: deviceId,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (!online) ...[
                      const SizedBox(height: DesignTokens.spaceLg),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: DesignTokens.spaceSm),
                          Expanded(
                            child: Text(
                              l10n.deviceControlOfflineNote,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Satu ubin aksi: badge ikon 40 dp, judul dan keterangan singkat.
class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(DesignTokens.radiusCard);

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: PressableSurface(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: DesignTokens.kpiBadgeSize,
                height: DesignTokens.kpiBadgeSize,
                decoration: ShapeDecoration(
                  color: background,
                  shape: const CircleBorder(),
                ),
                child: Icon(icon, size: 20, color: foreground),
              ),
              const SizedBox(height: DesignTokens.spaceSm),
              Text(
                label,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.25,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu Volume — satu perintah `set_volume` per penyesuaian selesai.
///
/// Angka memakai `tabularFigures` agar tidak bergeser saat slider digeser.
class _VolumeCard extends ConsumerStatefulWidget {
  const _VolumeCard({required this.device});

  final Device device;

  @override
  ConsumerState<_VolumeCard> createState() => _VolumeCardState();
}

class _VolumeCardState extends ConsumerState<_VolumeCard> {
  int _volume = 70;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final deviceId = widget.device.deviceId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.deviceControlTitle),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.spacePage,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              DesignTokens.spaceLg,
              DesignTokens.spaceMd,
              DesignTokens.spaceLg,
              DesignTokens.spaceSm,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.volume_up_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: DesignTokens.spaceSm),
                    Expanded(
                      child: Text(
                        l10n.commandsVolumeLabel,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '$_volume',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _volume.toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: '$_volume',
                  onChanged: (value) => setState(() => _volume = value.round()),
                  // Satu perintah per penyesuaian selesai — bukan per geseran.
                  onChangeEnd: (value) => sendCommandAction(
                    context,
                    ref,
                    deviceId: deviceId,
                    type: CommandType.setVolume,
                    payload: DeviceCommand.buildPayload(
                      CommandType.setVolume,
                      level: value.round(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Dua kartu ringkasan aktivitas: "Kejadian terakhir" dan "Perintah terakhir".
///
/// Masing-masing punya container sendiri agar baris tidak lagi mengambang di
/// antara kartu Kontrol dan tepi layar. Saringan severity sengaja tidak
/// ditampilkan di sini: kartu hanya memuat beberapa kejadian terbaru,
/// sedangkan saringan menyeluruh (query server + paginasi) ada di Log koneksi.
class _ActivityTimeline extends StatelessWidget {
  const _ActivityTimeline({required this.deviceId});

  final String deviceId;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _EventsSection(deviceId: deviceId),
        _CommandsSection(deviceId: deviceId),
        const SizedBox(height: DesignTokens.spaceSection),
      ],
    );
  }
}

class _EventsSection extends ConsumerWidget {
  const _EventsSection({required this.deviceId});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(eventsProvider(deviceId));
    final items = (async.value ?? const <DeviceEvent>[])
        .take(4)
        .toList(growable: false);
    final now = ref.watch(nowProvider)();

    final Widget content;
    if (async.isLoading && !async.hasValue) {
      content = const _ActivityCardSkeleton(lines: 2);
    } else if (async.hasError && !async.hasValue) {
      content = _ActivityError(
        error: async.error,
        onRetry: () => ref.invalidate(eventsProvider(deviceId)),
      );
    } else if (items.isEmpty) {
      content = _ActivityEmpty(message: l10n.eventsEmptyBody);
    } else {
      content = Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            _EventRow(
              event: items[i],
              time: RelativeTime.format(items[i].createdAt, now, l10n: l10n),
            ),
            if (i < items.length - 1) const _ActivityDivider(),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.deviceEventsTitle,
          action: TextButton(
            onPressed: () => const ConnectionLogsPath().push(context),
            child: Text(l10n.commonSeeAll),
          ),
        ),
        _ActivityCard(child: content),
      ],
    );
  }
}

class _CommandsSection extends ConsumerWidget {
  const _CommandsSection({required this.deviceId});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(commandsProvider(deviceId));
    final items = (async.value ?? const <DeviceCommand>[])
        .take(3)
        .toList(growable: false);
    final now = ref.watch(nowProvider)();

    final Widget content;
    if (async.isLoading && !async.hasValue) {
      content = const _ActivityCardSkeleton(lines: 2);
    } else if (async.hasError && !async.hasValue) {
      content = _ActivityError(
        error: async.error,
        onRetry: () => ref.invalidate(commandsProvider(deviceId)),
      );
    } else if (items.isEmpty) {
      content = _ActivityEmpty(message: l10n.deviceCommandsEmpty);
    } else {
      content = Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            _CommandRow(command: items[i], now: now),
            if (i < items.length - 1) const _ActivityDivider(),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.deviceCommandsTitle,
          action: TextButton(
            onPressed: () => DeviceCommandsPath(deviceId).push(context),
            child: Text(l10n.commonSeeAll),
          ),
        ),
        _ActivityCard(child: content),
      ],
    );
  }
}

/// Kartu ringan yang membungkus daftar ringkasan aktivitas.
///
/// Permukaannya sama dengan kartu aktivitas Beranda (`surfaceContainerLowest`
/// + hairline) supaya kedua tab tidak terasa seperti dua aplikasi berbeda.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacePage),
      child: Material(
        color: colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

class _ActivityDivider extends StatelessWidget {
  const _ActivityDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: DesignTokens.spaceLg,
      endIndent: DesignTokens.spaceLg,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

class _ActivityCardSkeleton extends StatelessWidget {
  const _ActivityCardSkeleton({required this.lines});

  final int lines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(DesignTokens.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < lines; i++) ...[
            const Skeleton.line(),
            if (i < lines - 1) const SizedBox(height: DesignTokens.spaceMd),
          ],
        ],
      ),
    );
  }
}

class _ActivityEmpty extends StatelessWidget {
  const _ActivityEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(DesignTokens.spaceLg),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Baris error ringkas di dalam kartu: pesan + aksi coba lagi.
class _ActivityError extends StatelessWidget {
  const _ActivityError({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final err = error;
    final message = err is AppFailure
        ? failureMessage(err, l10n)
        : l10n.stateErrorBody;
    return Padding(
      padding: const EdgeInsets.all(DesignTokens.spaceLg),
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

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event, required this.time});

  final DeviceEvent event;
  final String time;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (icon, tone) = switch (event.severity) {
      EventSeverity.info => (Icons.info_outline_rounded, AppStatusTone.neutral),
      EventSeverity.warning => (
        Icons.warning_amber_rounded,
        AppStatusTone.warn,
      ),
      EventSeverity.error => (Icons.error_outline_rounded, AppStatusTone.bad),
    };
    final palette = _tonePalette(context, tone);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spaceLg,
        vertical: DesignTokens.spaceMd,
      ),
      child: Row(
        children: [
          _ActivityIcon(icon: icon, palette: palette),
          const SizedBox(width: DesignTokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.message,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '$time · ${eventCategoryLabel(event.type, l10n)}',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: DesignTokens.spaceSm),
          StatusChip(
            label: switch (event.severity) {
              EventSeverity.info => l10n.eventsSeverityInfo,
              EventSeverity.warning => l10n.eventsSeverityWarning,
              EventSeverity.error => l10n.eventsSeverityError,
            },
            tone: tone,
            isDense: true,
          ),
        ],
      ),
    );
  }
}

class _CommandRow extends StatelessWidget {
  const _CommandRow({required this.command, required this.now});

  final DeviceCommand command;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final tone = commandStatusTone(command.status);
    final palette = _tonePalette(context, tone);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spaceLg,
        vertical: DesignTokens.spaceMd,
      ),
      child: Row(
        children: [
          _ActivityIcon(icon: commandIcon(command.type), palette: palette),
          const SizedBox(width: DesignTokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  commandTitle(command.type, l10n),
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  commandTimeLine(command, now, l10n),
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: DesignTokens.spaceSm),
          StatusChip(
            label: commandStatusLabel(command.status, l10n),
            tone: tone,
            isDense: true,
          ),
        ],
      ),
    );
  }
}

/// Ikon leading 40 dp dengan latar tonal sesuai tingkat kepentingan.
class _ActivityIcon extends StatelessWidget {
  const _ActivityIcon({required this.icon, required this.palette});

  final IconData icon;
  final StatusPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: palette.container,
        shape: const CircleBorder(),
      ),
      child: Icon(icon, size: 20, color: palette.content),
    );
  }
}

/// Palet status untuk leading icon. `info` memakai pasangan tertiary karena
/// `StatusColors` hanya menyimpan nada status tetap (ok/bad/warn/neutral).
StatusPalette _tonePalette(BuildContext context, AppStatusTone tone) {
  final palette = StatusColors.of(context);
  final colorScheme = Theme.of(context).colorScheme;
  return switch (tone) {
    AppStatusTone.ok => palette.ok,
    AppStatusTone.bad => palette.bad,
    AppStatusTone.warn => palette.warn,
    AppStatusTone.neutral => palette.neutral,
    AppStatusTone.info => StatusPalette(
      solid: colorScheme.tertiary,
      container: colorScheme.tertiaryContainer,
      content: colorScheme.onTertiaryContainer,
    ),
  };
}

/// Skeleton mengikuti susunan akhir (hero → aksi cepat → aktivitas) agar
/// konten tidak melompat saat data perangkat tiba.
class _DevicesLoading extends StatelessWidget {
  const _DevicesLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(DesignTokens.spacePage),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Skeleton(
            height: 132,
            borderRadius: BorderRadius.all(
              Radius.circular(DesignTokens.radiusHero),
            ),
          ),
          SizedBox(height: DesignTokens.spaceSection),
          Skeleton.line(width: 120),
          SizedBox(height: DesignTokens.spaceSm),
          Skeleton.card(),
          SizedBox(height: DesignTokens.spaceSection),
          Skeleton.line(width: 140),
          SizedBox(height: DesignTokens.spaceSm),
          Skeleton.card(),
        ],
      ),
    );
  }
}
