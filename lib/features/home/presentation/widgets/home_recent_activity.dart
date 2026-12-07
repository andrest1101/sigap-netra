import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/time/now_provider.dart';
import '../../../../core/utils/relative_time.dart';
import '../../../../core/widgets/pressable_surface.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/staggered_in.dart';
import '../../../../core/widgets/thumbnail_tile.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../devices/presentation/providers/devices_providers.dart';
import '../../../media/presentation/providers/media_providers.dart';
import '../../../monitoring/domain/entities/detection.dart';
import '../../../monitoring/presentation/providers/monitoring_providers.dart';
import 'home_failure_text.dart';

/// Lima pembacaan terbaru (semua status) + "Lihat semua" ke Riwayat.
///
/// Tiap baris memakai thumbnail kategori, judul jenis pembacaan, nilai, jam
/// dan label hari, lalu badge status validasi. Tap baris membuka detail.
class RecentActivitySection extends ConsumerWidget {
  const RecentActivitySection({super.key});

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
            message: homeFailureText(context, latest.error!),
            onRetry: () => ref.invalidate(
              rawLatestDetectionsProvider((deviceId: deviceId!, limit: 100)),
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
