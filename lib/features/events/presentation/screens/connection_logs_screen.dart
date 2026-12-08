import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/time/now_provider.dart';
import '../../../../core/utils/day_groups.dart';
import '../../../../core/widgets/back_app_bar.dart';
import '../../../../core/widgets/animated_notice.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/day_group_header.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/failure_message.dart';
import '../../../../core/widgets/filter_chip_row.dart';
import '../../../../core/widgets/motion_switcher.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/segmented_track.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/staggered_in.dart';
import '../../../../core/widgets/state_entrance.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../commands/domain/entities/device_command.dart';
import '../../../commands/presentation/providers/commands_providers.dart';
import '../../../commands/presentation/widgets/command_tile.dart';
import '../../../devices/presentation/providers/devices_providers.dart';
import '../../domain/entities/device_event.dart';
import '../../domain/entities/event_page.dart';
import '../providers/events_providers.dart';
import '../widgets/event_tile.dart';

/// Log koneksi/sinkronisasi dan perintah perangkat.
///
/// Tab Koneksi punya dua mode yang jujur berbeda:
/// - **Semua** (streaming realtime, 50 kejadian terbaru) + catatan batas itu;
/// - **saringan severity** (query server `getEventsPage` dengan indeks
///   `severity + createdAt` + halaman "Muat lagi"), supaya riwayat lebih tua
///   tetap terjangkau tanpa mengunduh seluruh koleksi.
///
/// Tab Kontrol hanya menampilkan riwayat perintah (baca-saja) dengan tautan ke
/// layar Kontrol jarak jauh yang punya aksi kirim. Tile perintah dipakai
/// bersama kedua layar supaya bahasa status tidak pernah divergen.
class ConnectionLogsScreen extends ConsumerStatefulWidget {
  const ConnectionLogsScreen({this.deviceId, super.key});

  final String? deviceId;

  @override
  ConsumerState<ConnectionLogsScreen> createState() =>
      _ConnectionLogsScreenState();
}

class _ConnectionLogsScreenState extends ConsumerState<ConnectionLogsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  EventSeverity? _severity;

  // Mode saringan (server-side): daftar halaman terakumulasi + kursor.
  List<DeviceEvent> _pageItems = const <DeviceEvent>[];
  EventPageCursor? _nextCursor;
  bool _pageLoading = false;
  Object? _pageError;

  /// Penjaga balapan: hasil fetch lama dibuang bila saringan berubah lagi
  /// sebelum permintaan selesai.
  int _fetchGeneration = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String? get _deviceId => widget.deviceId ?? ref.read(primaryDeviceIdProvider);

  void _onSeverityChanged(EventSeverity? value) {
    if (value == _severity) return;
    setState(() {
      _severity = value;
      _pageItems = const <DeviceEvent>[];
      _nextCursor = null;
      _pageError = null;
      _pageLoading = value != null;
    });
    if (value != null) unawaited(_loadPage(reset: true));
  }

  Future<void> _loadPage({required bool reset}) async {
    final deviceId = _deviceId;
    final severity = _severity;
    if (deviceId == null || severity == null) return;
    final generation = ++_fetchGeneration;
    setState(() {
      _pageLoading = true;
      _pageError = null;
    });
    try {
      final page = await ref
          .read(getEventsPageProvider)
          .call(
            deviceId: deviceId,
            severity: severity,
            limit: kEventsPageSize,
            startAfter: reset ? null : _nextCursor,
          );
      if (!mounted || generation != _fetchGeneration) return;
      setState(() {
        _pageItems = reset ? page.items : [..._pageItems, ...page.items];
        _nextCursor = page.nextCursor;
        _pageLoading = false;
      });
    } catch (error) {
      if (!mounted || generation != _fetchGeneration) return;
      setState(() {
        _pageError = error;
        _pageLoading = false;
      });
    }
  }

  Future<void> _refreshRealtime(String deviceId) {
    ref.invalidate(rawEventsProvider(deviceId));
    return ref.read(rawEventsProvider(deviceId).future);
  }

  Future<void> _refreshCommands(String? deviceId) async {
    if (deviceId == null) return;
    ref.invalidate(rawCommandsProvider(deviceId));
    await ref.read(rawCommandsProvider(deviceId).future);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Layar ini juga bisa dibuka tanpa konteks perangkat (dari Pengaturan).
    // Tanpa perangkat eksplisit kita jatuh ke perangkat utama: schema tidak
    // mengizinkan query lintas perangkat.
    final deviceId = widget.deviceId ?? ref.watch(primaryDeviceIdProvider);
    final eventsAsync = deviceId == null
        ? null
        : ref.watch(eventsProvider(deviceId));
    final commandsAsync = ref.watch(commandsProvider(deviceId));
    final realtimeEvents = eventsAsync?.value ?? const <DeviceEvent>[];
    final commands = commandsAsync.value ?? const <DeviceCommand>[];
    final now = ref.watch(nowProvider)();
    final showLatestNote =
        deviceId != null && _severity == null && realtimeEvents.isNotEmpty;
    final dataFromCache =
        ref.watch(eventsFromCacheProvider(deviceId)) ||
        ref.watch(commandsFromCacheProvider(deviceId));

    return Scaffold(
      appBar: BackAppBar(
        title: Text(l10n.eventsTitle),
        fallbackRoute: AppRoutes.devices,
      ),
      body: ContentWidth(
        child: StateEntrance(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedNotice(
                child: dataFromCache ? const OfflineBanner() : null,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  DesignTokens.spacePage,
                  DesignTokens.spaceMd,
                  DesignTokens.spacePage,
                  DesignTokens.spaceSm,
                ),
                child: AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, _) => SegmentedTrack<int>(
                    selected: _tabController.index,
                    onChanged: _tabController.animateTo,
                    options: [
                      SegmentedTrackOption(
                        value: 0,
                        label: l10n.eventsTabLabel,
                        icon: Icons.hub_outlined,
                      ),
                      SegmentedTrackOption(
                        value: 1,
                        label: l10n.commandsTitle,
                        icon: Icons.terminal_rounded,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildEventsTab(
                      context,
                      deviceId: deviceId,
                      eventsAsync: eventsAsync,
                      realtimeEvents: realtimeEvents,
                      now: now,
                      showLatestNote: showLatestNote,
                    ),
                    _buildCommandsTab(
                      context,
                      deviceId: deviceId,
                      commandsAsync: commandsAsync,
                      commands: commands,
                      now: now,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventsTab(
    BuildContext context, {
    required String? deviceId,
    required AsyncValue<List<DeviceEvent>>? eventsAsync,
    required List<DeviceEvent> realtimeEvents,
    required DateTime now,
    required bool showLatestNote,
  }) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (deviceId != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DesignTokens.spacePage,
              DesignTokens.spaceXs,
              DesignTokens.spacePage,
              0,
            ),
            child: FilterChipRow<EventSeverity>(
              scrollable: true,
              selected: _severity,
              onChanged: _onSeverityChanged,
              options: [
                (label: l10n.historyFilterAll, icon: null, value: null),
                (
                  label: l10n.eventsSeverityInfo,
                  icon: Icons.info_outline_rounded,
                  value: EventSeverity.info,
                ),
                (
                  label: l10n.eventsSeverityWarning,
                  icon: Icons.warning_amber_rounded,
                  value: EventSeverity.warning,
                ),
                (
                  label: l10n.eventsSeverityError,
                  icon: Icons.error_outline_rounded,
                  value: EventSeverity.error,
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            DesignTokens.spacePage,
            DesignTokens.spaceSm,
            DesignTokens.spacePage,
            0,
          ),
          child: MotionSwitcher(
            child: _severity != null
                ? _HistoryModeStrip(
                    key: const ValueKey('history-mode'),
                    severity: _severity!,
                    onBackToRealtime: () => _onSeverityChanged(null),
                  )
                : showLatestNote
                ? _LiveNote(
                    key: const ValueKey('live-note'),
                    count: realtimeEvents.length,
                  )
                : const SizedBox.shrink(key: ValueKey('no-note')),
          ),
        ),
        Expanded(
          child: _severity == null
              ? _AsyncLogBody<DeviceEvent>(
                  async: eventsAsync,
                  isEmpty: realtimeEvents.isEmpty,
                  emptyTitle: deviceId == null
                      ? l10n.commandsNoDeviceTitle
                      : l10n.eventsEmptyTitle,
                  emptyBody: deviceId == null
                      ? l10n.eventsNoDeviceBody
                      : l10n.eventsEmptyBody,
                  emptyIcon: deviceId == null
                      ? Icons.devices_other_outlined
                      : Icons.hub_outlined,
                  emptyAction: deviceId == null
                      ? FilledButton.tonalIcon(
                          onPressed: () => const DevicesPath().go(context),
                          icon: const Icon(
                            Icons.devices_other_rounded,
                            size: 18,
                          ),
                          label: Text(l10n.commandsOpenDevices),
                        )
                      : null,
                  onRetry: deviceId == null
                      ? null
                      : () => ref.invalidate(rawEventsProvider(deviceId)),
                  builder: (context) => RefreshIndicator(
                    onRefresh: () => _refreshRealtime(deviceId!),
                    child: _EventTimeline(events: realtimeEvents, now: now),
                  ),
                )
              : _PagedEventList(
                  loading: _pageLoading && _pageItems.isEmpty,
                  error: _pageError,
                  items: _pageItems,
                  nextCursor: _nextCursor,
                  onLoadMore: () => _loadPage(reset: false),
                  onRetry: () => _loadPage(reset: true),
                  onRefresh: () => _loadPage(reset: true),
                  now: now,
                ),
        ),
      ],
    );
  }

  Widget _buildCommandsTab(
    BuildContext context, {
    required String? deviceId,
    required AsyncValue<List<DeviceCommand>> commandsAsync,
    required List<DeviceCommand> commands,
    required DateTime now,
  }) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            DesignTokens.spacePage,
            DesignTokens.spaceMd,
            DesignTokens.spacePage,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.commandsHistoryTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: deviceId == null
                    ? null
                    : () => ConnectionControlPath(deviceId).push(context),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: Text(l10n.eventsOpenControl),
              ),
            ],
          ),
        ),
        Expanded(
          child: _AsyncLogBody<DeviceCommand>(
            async: commandsAsync,
            isEmpty: commands.isEmpty,
            emptyTitle: l10n.commandsEmptyTitle,
            emptyBody: l10n.commandsEmptyBody,
            emptyIcon: Icons.terminal_rounded,
            emptyAction: deviceId == null
                ? FilledButton.tonalIcon(
                    onPressed: () => const DevicesPath().go(context),
                    icon: const Icon(Icons.devices_other_rounded, size: 18),
                    label: Text(l10n.commandsOpenDevices),
                  )
                : FilledButton.tonalIcon(
                    onPressed: () =>
                        ConnectionControlPath(deviceId).push(context),
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: Text(l10n.eventsOpenControl),
                  ),
            onRetry: deviceId == null
                ? null
                : () => ref.invalidate(rawCommandsProvider(deviceId)),
            builder: (context) => RefreshIndicator(
              onRefresh: () => _refreshCommands(deviceId),
              child: _CommandTimeline(commands: commands, now: now),
            ),
          ),
        ),
      ],
    );
  }
}

/// Catatan mode realtime: jumlah kejadian yang sedang dipantau.
class _LiveNote extends StatelessWidget {
  const _LiveNote({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 5),
          child: StatusDot(tone: AppStatusTone.ok, size: 8),
        ),
        const SizedBox(width: DesignTokens.spaceSm),
        Expanded(
          child: Text(
            l10n.eventsLatestNote(count),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Strip mode saat pengguna sedang menjelajah riwayat lewat saringan.
///
/// Menegaskan bahwa daftar di bawah bukan lagi realtime, dan memberi jalan
/// satu ketuk untuk kembali.
class _HistoryModeStrip extends StatelessWidget {
  const _HistoryModeStrip({
    required this.severity,
    required this.onBackToRealtime,
    super.key,
  });

  final EventSeverity severity;
  final VoidCallback onBackToRealtime;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final label = switch (severity) {
      EventSeverity.info => l10n.eventsSeverityInfo,
      EventSeverity.warning => l10n.eventsSeverityWarning,
      EventSeverity.error => l10n.eventsSeverityError,
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(
        DesignTokens.spaceMd,
        DesignTokens.spaceXs,
        DesignTokens.spaceXs,
        DesignTokens.spaceXs,
      ),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(DesignTokens.radiusInput),
      ),
      child: Row(
        children: [
          Icon(
            Icons.history_rounded,
            size: 18,
            color: colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: DesignTokens.spaceSm),
          Expanded(
            child: Text(
              l10n.eventsBrowsingHistory(label),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onBackToRealtime,
            child: Text(l10n.eventsBackToRealtime),
          ),
        ],
      ),
    );
  }
}

/// Timeline event dengan kepala kelompok harian.
class _EventTimeline extends StatelessWidget {
  const _EventTimeline({required this.events, required this.now, this.footer});

  final List<DeviceEvent> events;
  final DateTime now;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final groups = groupByDay(events, (event) => event.createdAt);
    var index = 0;
    final children = <Widget>[];
    for (final group in groups) {
      children.add(DayGroupHeader(day: group.day, now: now));
      for (final event in group.items) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: DesignTokens.spaceSm),
            child: StaggeredIn(
              index: index++,
              child: EventTile(event: event, now: now),
            ),
          ),
        );
      }
    }
    if (footer != null) children.add(footer!);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(DesignTokens.spacePage),
      children: children,
    );
  }
}

/// Timeline riwayat perintah dengan kepala kelompok harian.
class _CommandTimeline extends StatelessWidget {
  const _CommandTimeline({required this.commands, required this.now});

  final List<DeviceCommand> commands;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final groups = groupByDay(commands, (command) => command.createdAt);
    var index = 0;
    final children = <Widget>[];
    for (final group in groups) {
      children.add(DayGroupHeader(day: group.day, now: now));
      for (final command in group.items) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: DesignTokens.spaceSm),
            child: StaggeredIn(
              index: index++,
              child: CommandTile(command: command, now: now),
            ),
          ),
        );
      }
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(DesignTokens.spacePage),
      children: children,
    );
  }
}

/// Daftar event mode saringan: halaman server + "Muat lagi" + catatan habis.
class _PagedEventList extends StatelessWidget {
  const _PagedEventList({
    required this.loading,
    required this.error,
    required this.items,
    required this.nextCursor,
    required this.onLoadMore,
    required this.onRetry,
    required this.onRefresh,
    required this.now,
  });

  final bool loading;
  final Object? error;
  final List<DeviceEvent> items;
  final EventPageCursor? nextCursor;
  final VoidCallback onLoadMore;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (error != null && items.isEmpty) {
      return ErrorView(
        message: _failureText(context, error!),
        onRetry: onRetry,
      );
    }
    if (loading && items.isEmpty) {
      return const SkeletonList(itemCount: 4);
    }
    if (items.isEmpty) {
      return EmptyView(
        title: l10n.eventsEmptyTitle,
        message: l10n.eventsEmptyBody,
        icon: Icons.hub_outlined,
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: _EventTimeline(
        events: items,
        now: now,
        footer: Padding(
          padding: const EdgeInsets.only(top: DesignTokens.spaceSm),
          child: _PagedFooter(
            loading: loading,
            hasMore: nextCursor != null,
            error: error,
            onLoadMore: onLoadMore,
            onRetry: onRetry,
          ),
        ),
      ),
    );
  }
}

/// Footer daftar berhalaman: tombol muat lagi / spinner / catatan habis.
///
/// Gagal memuat halaman berikutnya tidak menghapus daftar yang sudah tampil —
/// hanya baris retry yang muncul di bawah.
class _PagedFooter extends StatelessWidget {
  const _PagedFooter({
    required this.loading,
    required this.hasMore,
    required this.error,
    required this.onLoadMore,
    required this.onRetry,
  });

  final bool loading;
  final bool hasMore;
  final Object? error;
  final VoidCallback onLoadMore;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (error != null) {
      return Container(
        padding: const EdgeInsets.fromLTRB(
          DesignTokens.spaceMd,
          DesignTokens.spaceXs,
          DesignTokens.spaceXs,
          DesignTokens.spaceXs,
        ),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(DesignTokens.radiusInput),
        ),
        child: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: colorScheme.onErrorContainer,
            ),
            const SizedBox(width: DesignTokens.spaceSm),
            Expanded(
              child: Text(
                l10n.stateErrorBody,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onErrorContainer,
                ),
              ),
            ),
            TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
          ],
        ),
      );
    }
    if (loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(DesignTokens.spaceMd),
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }
    if (hasMore) {
      return Center(
        child: FilledButton.tonalIcon(
          onPressed: onLoadMore,
          icon: const Icon(Icons.expand_more_rounded),
          label: Text(l10n.commonLoadMore),
        ),
      );
    }
    return Center(
      child: Text(
        l10n.eventsAllLoaded,
        style: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Body satu tab log: membedakan loading / error / kosong / data.
///
/// [async] null berarti tidak ada perangkat terpilih — tampil sebagai kosong,
/// bukan error, karena memang tidak ada yang bisa dimuat.
class _AsyncLogBody<T> extends StatelessWidget {
  const _AsyncLogBody({
    required this.async,
    required this.isEmpty,
    required this.emptyTitle,
    required this.emptyBody,
    required this.emptyIcon,
    required this.builder,
    this.emptyAction,
    this.onRetry,
  });

  final AsyncValue<List<T>>? async;
  final bool isEmpty;
  final String emptyTitle;
  final String emptyBody;
  final IconData emptyIcon;
  final Widget? emptyAction;
  final VoidCallback? onRetry;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final value = async;
    final Widget content;
    final String stateKey;
    if (value != null && value.hasError && !value.hasValue) {
      stateKey = 'error';
      content = ErrorView(
        message: _failureText(context, value.error!),
        onRetry: onRetry,
      );
    } else if (value != null && value.isLoading && !value.hasValue) {
      stateKey = 'loading';
      content = const SkeletonList(itemCount: 4);
    } else if (value == null || isEmpty) {
      stateKey = 'empty';
      content = EmptyView(
        title: emptyTitle,
        message: emptyBody,
        icon: emptyIcon,
        action: emptyAction,
      );
    } else {
      stateKey = 'data';
      content = builder(context);
    }
    return MotionSwitcher(
      child: KeyedSubtree(key: ValueKey(stateKey), child: content),
    );
  }
}

/// Pesan error siap tampil untuk widget mana pun di file ini.
String _failureText(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  if (error is AppFailure) return failureMessage(error, l10n);
  return l10n.stateErrorBody;
}
