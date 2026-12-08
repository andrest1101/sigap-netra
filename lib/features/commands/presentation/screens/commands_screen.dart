import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/time/now_provider.dart';
import '../../../../core/utils/relative_time.dart';
import '../../../../core/widgets/action_tile.dart';
import '../../../../core/widgets/animated_notice.dart';
import '../../../../core/widgets/back_app_bar.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/failure_message.dart';
import '../../../../core/widgets/gradient_pill_button.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/staggered_in.dart';
import '../../../../core/widgets/state_entrance.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../devices/domain/entities/device.dart';
import '../../../devices/presentation/providers/devices_providers.dart';
import '../../../devices/presentation/widgets/device_connectivity_display.dart';
import '../../domain/entities/device_command.dart';
import '../command_actions.dart';
import '../providers/commands_providers.dart';
import '../widgets/command_presentation.dart';
import '../widgets/command_tile.dart';

/// Kontrol perintah jarak jauh.
///
/// Hierarki: konteks perangkat → satu aksi utama (Sinkronkan sekarang) → empat
/// aksi lain dalam kartu → riwayat. Aksi kirim/sheet/konfirmasi tetap memakai
/// `command_actions.dart` yang sama dengan pintasan Kontrol di tab Perangkat.
/// Status `pending` dibahas jujur "Menunggu alat · …" karena perintah yang
/// dikirim saat alat offline tetap dieksekusi saat alat tersambung kembali.
class CommandsScreen extends ConsumerWidget {
  const CommandsScreen({
    this.deviceId,
    this.fallbackRoute = AppRoutes.devices,
    super.key,
  });

  final String? deviceId;

  /// Tujuan tombol kembali saat layar dibuka tanpa stack (deep-link).
  ///
  /// Default tab Perangkat; route Kontrol di bawah Log mengirim path Log agar
  /// pengguna kembali ke konteks asalnya.
  final String fallbackRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final resolvedId = deviceId ?? ref.watch(primaryDeviceIdProvider);
    final deviceAsync = resolvedId == null
        ? null
        : ref.watch(deviceProvider(resolvedId));
    final device = deviceAsync?.value;
    final commandsAsync = ref.watch(commandsProvider(resolvedId));
    final items = commandsAsync.value ?? const <DeviceCommand>[];
    final dataFromCache = ref.watch(commandsFromCacheProvider(resolvedId));
    final now = ref.watch(nowProvider)();
    final pendingCount = items
        .where((command) => command.status == CommandStatus.pending)
        .length;

    Future<void> refresh() async {
      if (resolvedId == null) return;
      ref.invalidate(rawCommandsProvider(resolvedId));
      await ref.read(rawCommandsProvider(resolvedId).future);
    }

    return Scaffold(
      appBar: BackAppBar(
        title: Text(l10n.commandsTitle),
        fallbackRoute: fallbackRoute,
      ),
      body: ContentWidth(
        child: StateEntrance(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedNotice(
                child: dataFromCache ? const OfflineBanner() : null,
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spacePage,
                      DesignTokens.spaceMd,
                      DesignTokens.spacePage,
                      DesignTokens.spaceSection,
                    ),
                    children: [
                      if (resolvedId == null)
                        const StaggeredIn(index: 0, child: _NoDeviceNotice())
                      else if (device != null)
                        StaggeredIn(
                          index: 0,
                          child: _DeviceContextCard(device: device, now: now),
                        )
                      else if (deviceAsync?.isLoading ?? false)
                        const StaggeredIn(
                          index: 0,
                          child: _DeviceContextSkeleton(),
                        )
                      else if (deviceAsync?.hasError ?? false)
                        StaggeredIn(
                          index: 0,
                          child: _DeviceContextError(
                            onRetry: () =>
                                ref.invalidate(rawDeviceProvider(resolvedId)),
                          ),
                        ),
                      StaggeredIn(
                        index: 1,
                        child: SectionHeader.inset(
                          title: l10n.commandsQuickActions,
                          dense: true,
                        ),
                      ),
                      StaggeredIn(
                        index: 2,
                        child: GradientPillButton(
                          label: commandTitle(CommandType.syncNow, l10n),
                          icon: commandIcon(CommandType.syncNow),
                          onPressed: resolvedId == null
                              ? null
                              : () => sendCommandAction(
                                  context,
                                  ref,
                                  deviceId: resolvedId,
                                  type: CommandType.syncNow,
                                ),
                        ),
                      ),
                      const SizedBox(height: DesignTokens.spaceMd),
                      StaggeredIn(
                        index: 3,
                        child: SectionCard(
                          divide: true,
                          dividerIndent: DesignTokens.spaceLg,
                          children: [
                            _actionTile(
                              context,
                              ref,
                              l10n,
                              resolvedId,
                              CommandType.speakText,
                              l10n.commandsSpeakTextBody,
                            ),
                            _actionTile(
                              context,
                              ref,
                              l10n,
                              resolvedId,
                              CommandType.setVolume,
                              l10n.commandsSetVolumeBody,
                            ),
                            _actionTile(
                              context,
                              ref,
                              l10n,
                              resolvedId,
                              CommandType.restart,
                              l10n.commandsRestartBody,
                              iconColor: StatusColors.of(context).bad.solid,
                            ),
                            _actionTile(
                              context,
                              ref,
                              l10n,
                              resolvedId,
                              CommandType.reprovision,
                              l10n.commandsReprovisionBody,
                              iconColor: StatusColors.of(context).warn.solid,
                            ),
                          ],
                        ),
                      ),
                      if (pendingCount > 0) ...[
                        const SizedBox(height: DesignTokens.spaceMd),
                        StaggeredIn(
                          index: 4,
                          child: _PendingNotice(count: pendingCount),
                        ),
                      ],
                      StaggeredIn(
                        index: 5,
                        child: SectionHeader.inset(
                          title: l10n.commandsHistoryTitle,
                        ),
                      ),
                      if (items.isNotEmpty) ...[
                        StaggeredIn(
                          index: 6,
                          child: _HistorySummary(items: items),
                        ),
                        const SizedBox(height: DesignTokens.spaceSm),
                      ],
                      StaggeredIn(
                        index: 6,
                        child: _CommandsHistory(
                          async: commandsAsync,
                          items: items,
                          now: now,
                          onRetry: () =>
                              ref.invalidate(rawCommandsProvider(resolvedId)),
                          onSendFirst: resolvedId == null
                              ? null
                              : () => sendCommandAction(
                                  context,
                                  ref,
                                  deviceId: resolvedId,
                                  type: CommandType.syncNow,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ActionTile _actionTile(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String? deviceId,
    CommandType type,
    String subtitle, {
    Color? iconColor,
  }) {
    return ActionTile(
      icon: commandIcon(type),
      iconColor: iconColor,
      title: commandTitle(type, l10n),
      subtitle: subtitle,
      onTap: deviceId == null
          ? null
          : () {
              switch (type) {
                case CommandType.syncNow:
                  sendCommandAction(
                    context,
                    ref,
                    deviceId: deviceId,
                    type: CommandType.syncNow,
                  );
                case CommandType.speakText:
                  sendSpeakTextAction(context, ref, deviceId: deviceId);
                case CommandType.setVolume:
                  sendVolumeAction(context, ref, deviceId: deviceId);
                case CommandType.restart:
                  sendRestartAction(context, ref, deviceId: deviceId);
                case CommandType.reprovision:
                  DeviceWifiPath(deviceId).push(context);
              }
            },
    );
  }
}

/// Konteks perangkat: nama, status konektivitas, dan arti status itu.
///
/// Status konektivitas dihitung klien dari `lastSeen` (bukan field tersimpan),
/// jadi kartu ini ikut berubah saat heartbeat berhenti tanpa query tambahan.
class _DeviceContextCard extends StatelessWidget {
  const _DeviceContextCard({required this.device, required this.now});

  final Device device;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final pill = device.connectivity.toPillData(l10n);
    final isOnline = device.connectivity == DeviceConnectivity.online;

    return SectionCard(
      padding: const EdgeInsets.all(DesignTokens.spaceLg),
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.visibility_outlined,
                size: 22,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: DesignTokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.name,
                    style: textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: DesignTokens.spaceXs),
                  Wrap(
                    spacing: DesignTokens.spaceSm,
                    runSpacing: DesignTokens.spaceXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusChip(
                        label: pill.label,
                        tone: pill.tone,
                        icon: pill.icon,
                        isDense: true,
                      ),
                      if (device.lastSeen != null)
                        Text(
                          l10n.homeLastActiveBanner(
                            RelativeTime.format(
                              device.lastSeen,
                              now,
                              l10n: l10n,
                            ),
                          ),
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: DesignTokens.spaceMd),
        Text(
          isOnline
              ? l10n.commandsDeviceOnlineNote
              : l10n.commandsDeviceOfflineNote,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

/// Placeholder konteks perangkat selama dokumen pertama dimuat.
class _DeviceContextSkeleton extends StatelessWidget {
  const _DeviceContextSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SectionCard(
      padding: EdgeInsets.all(DesignTokens.spaceLg),
      children: [
        Row(
          children: [
            Skeleton(
              width: 44,
              height: 44,
              borderRadius: BorderRadius.all(Radius.circular(22)),
            ),
            SizedBox(width: DesignTokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton.line(width: 160),
                  SizedBox(height: DesignTokens.spaceXs),
                  Skeleton.line(width: 96),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Gagal memuat konteks perangkat: tetap jujur, aksi utama tidak diklaim siap.
class _DeviceContextError extends StatelessWidget {
  const _DeviceContextError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SectionCard(
      padding: const EdgeInsets.all(DesignTokens.spaceLg),
      children: [_HistoryError(message: l10n.stateErrorBody, onRetry: onRetry)],
    );
  }
}

/// Penjelasan tindakan saat belum ada perangkat terpilih.
class _NoDeviceNotice extends StatelessWidget {
  const _NoDeviceNotice();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SectionCard(
      padding: const EdgeInsets.all(DesignTokens.spaceLg),
      backgroundColor: colorScheme.surfaceContainerHigh,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(DesignTokens.spaceMd),
              ),
              child: Icon(
                Icons.devices_other_rounded,
                size: 20,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: DesignTokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.commandsNoDeviceTitle, style: textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    l10n.commandsNoDeviceBody,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: DesignTokens.spaceMd),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.tonalIcon(
            onPressed: () => const DevicesPath().go(context),
            icon: const Icon(Icons.devices_other_rounded, size: 18),
            label: Text(l10n.commandsOpenDevices),
          ),
        ),
      ],
    );
  }
}

/// Catatan perintah yang masih menunggu alat pada daftar yang dimuat.
class _PendingNotice extends StatelessWidget {
  const _PendingNotice({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = StatusColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spaceMd,
        vertical: DesignTokens.spaceSm,
      ),
      decoration: BoxDecoration(
        color: palette.warn.container,
        borderRadius: BorderRadius.circular(DesignTokens.radiusInput),
      ),
      child: Row(
        children: [
          Icon(
            Icons.hourglass_top_rounded,
            size: 18,
            color: palette.warn.content,
          ),
          const SizedBox(width: DesignTokens.spaceSm),
          Expanded(
            child: Text(
              l10n.commandsPendingNotice(count),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: palette.warn.content,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ringkasan status dari perintah yang dimuat (bukan klaim total cloud).
class _HistorySummary extends StatelessWidget {
  const _HistorySummary({required this.items});

  final List<DeviceCommand> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final waiting = items
        .where((command) => command.status == CommandStatus.pending)
        .length;
    final done = items
        .where((command) => command.status == CommandStatus.done)
        .length;
    final failed = items
        .where((command) => command.status == CommandStatus.failed)
        .length;

    return Wrap(
      spacing: DesignTokens.spaceSm,
      runSpacing: DesignTokens.spaceXs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (waiting > 0)
          StatusChip(
            label: l10n.commandsSummaryWaiting(waiting),
            tone: AppStatusTone.warn,
            isDense: true,
          ),
        if (done > 0)
          StatusChip(
            label: l10n.commandsSummaryDone(done),
            tone: AppStatusTone.ok,
            isDense: true,
          ),
        if (failed > 0)
          StatusChip(
            label: l10n.commandsSummaryFailed(failed),
            tone: AppStatusTone.bad,
            isDense: true,
          ),
        Text(
          l10n.commandsHistoryLoaded(items.length),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Riwayat perintah: loading, kosong, gagal, atau daftar dalam satu kartu.
class _CommandsHistory extends StatelessWidget {
  const _CommandsHistory({
    required this.async,
    required this.items,
    required this.now,
    required this.onRetry,
    this.onSendFirst,
  });

  final AsyncValue<List<DeviceCommand>> async;
  final List<DeviceCommand> items;
  final DateTime now;
  final VoidCallback onRetry;
  final VoidCallback? onSendFirst;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (async.hasError && !async.hasValue) {
      return SectionCard(
        padding: const EdgeInsets.all(DesignTokens.spaceLg),
        children: [
          _HistoryError(
            message: _failureText(context, async.error!),
            onRetry: onRetry,
          ),
        ],
      );
    }
    if (async.isLoading && !async.hasValue) {
      return const SectionCard(
        padding: EdgeInsets.all(DesignTokens.spaceLg),
        children: [
          Skeleton.line(),
          SizedBox(height: DesignTokens.spaceMd),
          Skeleton.line(),
          SizedBox(height: DesignTokens.spaceMd),
          Skeleton.line(),
        ],
      );
    }
    if (items.isEmpty) {
      return SectionCard(
        padding: const EdgeInsets.all(DesignTokens.spaceXl),
        children: [
          Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(DesignTokens.spaceMd),
                ),
                child: Icon(
                  Icons.terminal_rounded,
                  size: 22,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              Text(
                l10n.commandsEmptyTitle,
                style: Theme.of(context).textTheme.titleSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: DesignTokens.spaceXs),
              Text(
                l10n.commandsEmptyBody,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (onSendFirst != null) ...[
                const SizedBox(height: DesignTokens.spaceMd),
                FilledButton.tonalIcon(
                  onPressed: onSendFirst,
                  icon: const Icon(Icons.sync_rounded, size: 18),
                  label: Text(l10n.commandsEmptyAction),
                ),
              ],
            ],
          ),
        ],
      );
    }

    return SectionCard(
      divide: true,
      dividerIndent: DesignTokens.spaceLg,
      children: [
        for (final command in items)
          CommandTile(command: command, now: now, embedded: true),
      ],
    );
  }
}

class _HistoryError extends StatelessWidget {
  const _HistoryError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.error_outline_rounded, size: 20, color: colorScheme.error),
        const SizedBox(width: DesignTokens.spaceSm),
        Expanded(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
      ],
    );
  }
}

/// Pesan error siap tampil untuk widget mana pun di file ini.
String _failureText(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  if (error is AppFailure) return failureMessage(error, l10n);
  return l10n.stateErrorBody;
}
