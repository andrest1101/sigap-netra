import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/time/now_provider.dart';
import '../../../../core/utils/number_format_id.dart';
import '../../../../core/utils/relative_time.dart';
import '../../../../core/widgets/confirm_sheet.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/failure_message.dart';
import '../../../../core/widgets/large_title_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../devices/presentation/providers/devices_providers.dart';
import '../../../monitoring/domain/entities/detection.dart';
import '../../../settings/presentation/widgets/settings_avatar_button.dart';
import '../../../settings/presentation/widgets/simulation_badge.dart';
import '../providers/validation_providers.dart';
import '../widgets/validation_photo.dart';

/// Antrean validasi — identitas visual v3.
///
/// App bar large-title + progres "1 dari N" + SegmentedButton
/// Gabungan/Uang/Menu-Teks. Kartu teratas + dua kartu samar di belakang
/// (terlihat sebagai tumpukan 12 px di bawah kartu utama), aksi bawah
/// Tidak cocok (outlined `bad`) / Cocok (filled `ok`) sesuai `ui_spec.md`
/// §5.2, snackbar Urungkan 5 detik. Tombol selalu ada sebagai pasangan aksi
/// geser. Pergantian kartu dianimasikan (fade + slide
/// [DesignTokens.animationMedium]), dan area antrean punya tiga empty state
/// jujur: belum ada perangkat, antrean habis, atau filter sedang kosong.
enum _ValidationFilter { all, money, text }

class ValidationScreen extends ConsumerStatefulWidget {
  const ValidationScreen({super.key});

  @override
  ConsumerState<ValidationScreen> createState() => _ValidationScreenState();
}

class _ValidationScreenState extends ConsumerState<ValidationScreen> {
  _ValidationFilter _filter = _ValidationFilter.all;
  int _index = 0;
  bool _deciding = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final deviceId = ref.watch(primaryDeviceIdProvider);
    final pendingAsync = deviceId == null
        ? AsyncData<List<Detection>>(const <Detection>[])
        : ref.watch(pendingDetectionsProvider(deviceId));
    final pending = pendingAsync.value ?? const <Detection>[];
    final filtered = _applyFilter(pending);
    final clamped = filtered.isEmpty ? 0 : _index.clamp(0, filtered.length - 1);
    // Urutan state: loading/error dulu (data belum pasti), lalu "belum ada
    // perangkat", baru antrean — supaya pesan "semua selesai" tidak pernah
    // muncul sebelum data termuat atau saat perangkat belum terhubung.
    final hasData = pendingAsync.hasValue;

    return LargeTitleScaffold(
      title: l10n.validationTitle,
      tagline: l10n.validationHeaderSubtitle,
      gradientHeader: true,
      actions: const [SimulationBadge(), SettingsAvatarButton()],
      // Body memakai `Expanded` (tumpukan kartu mengisi sisa layar), jadi
      // wajib `fillRemaining` agar constraint vertikal terbatas.
      fillRemaining: true,
      body: !hasData
          ? pendingAsync.hasError
                ? ErrorView(
                    message: _messageFor(context, pendingAsync.error!),
                    onRetry: () =>
                        ref.invalidate(pendingDetectionsProvider(deviceId!)),
                  )
                : const LoadingView()
          : deviceId == null
          ? _NoDeviceQueue(l10n: l10n)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DesignTokens.spacePage,
                    DesignTokens.spaceSm,
                    DesignTokens.spacePage,
                    0,
                  ),
                  child: _FilterSegmented(
                    filter: _filter,
                    onChanged: (value) => setState(() {
                      _filter = value;
                      _index = 0;
                    }),
                  ),
                ),
                if (filtered.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spacePage,
                      DesignTokens.spaceMd,
                      DesignTokens.spacePage,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            l10n.validationProgressValue(
                              clamped + 1,
                              filtered.length,
                            ),
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        const SizedBox(height: DesignTokens.spaceXs),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusBadge,
                          ),
                          child: LinearProgressIndicator(
                            value: (clamped + 1) / filtered.length,
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: DesignTokens.animationMedium,
                    switchInCurve: DesignTokens.motionCurve,
                    switchOutCurve: DesignTokens.motionCurve,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.02),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: _buildQueue(
                      l10n: l10n,
                      pending: pending,
                      filtered: filtered,
                      clamped: clamped,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  /// Isi area antrean: tumpukan kartu atau salah satu empty state. Semua
  /// cabang diberi key agar [AnimatedSwitcher] menganimasikan pergantian.
  Widget _buildQueue({
    required AppLocalizations l10n,
    required List<Detection> pending,
    required List<Detection> filtered,
    required int clamped,
  }) {
    if (filtered.isNotEmpty) {
      final detection = filtered[clamped];
      return _ValidationStack(
        key: ValueKey('stack-${_filter.name}-${detection.id}'),
        detection: detection,
        queueBehind: filtered.skip(clamped + 1).take(2).toList(),
        onMatch: () => _decide(detection, ValidationStatus.match),
        onMismatch: () => _decide(detection, ValidationStatus.mismatch),
      );
    }
    // Antrean benar-benar habis → ajakan melihat Riwayat.
    if (pending.isEmpty) {
      return _EmptyQueue(key: const ValueKey('empty-done'), l10n: l10n);
    }
    // Masih ada antrean, tapi tidak ada yang cocok dengan filter aktif.
    return _FilteredEmptyQueue(
      key: const ValueKey('empty-filtered'),
      l10n: l10n,
      waitingElsewhere: pending.length,
      onShowAll: () => setState(() {
        _filter = _ValidationFilter.all;
        _index = 0;
      }),
    );
  }

  List<Detection> _applyFilter(List<Detection> pending) {
    switch (_filter) {
      case _ValidationFilter.all:
        return pending;
      case _ValidationFilter.money:
        return pending
            .where((d) => d.type == DetectionType.money)
            .toList(growable: false);
      case _ValidationFilter.text:
        return pending
            .where((d) => d.type == DetectionType.text)
            .toList(growable: false);
    }
  }

  Future<void> _decide(Detection detection, ValidationStatus status) async {
    // Guard ganda-tap: satu keputusan diproses sampai selesai sebelum yang
    // berikutnya, supaya tidak ada dua tulis untuk satu pembacaan.
    if (_deciding) return;
    _deciding = true;
    final l10n = AppLocalizations.of(context);
    final uid = ref.read(currentUserProvider)?.uid;
    HapticFeedback.lightImpact();

    try {
      await ref
          .read(submitValidationProvider)
          .call(
            deviceId: detection.deviceId,
            detectionId: detection.id,
            status: status,
            validatedBy: uid,
          );
    } catch (_) {
      _deciding = false;
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.validationSaveFailed)));
      }
      return;
    }
    _deciding = false;
    if (!mounted) return;

    showUndoSnackbar(
      context,
      message: l10n.validationSaved,
      actionLabel: l10n.validationUndoAction,
      onUndo: () async {
        try {
          await ref
              .read(undoValidationProvider)
              .call(
                deviceId: detection.deviceId,
                detectionId: detection.id,
                validatedBy: uid,
              );
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.validationUndoFailed)));
          }
          return;
        }
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.validationUndoDone)));
        }
      },
    );
  }

  String _messageFor(BuildContext context, Object error) {
    final l10n = AppLocalizations.of(context);
    if (error is AppFailure) return failureMessage(error, l10n);
    return l10n.stateErrorBody;
  }
}

class _FilterSegmented extends StatelessWidget {
  const _FilterSegmented({required this.filter, required this.onChanged});

  final _ValidationFilter filter;
  final ValueChanged<_ValidationFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedButton<_ValidationFilter>(
      segments: [
        ButtonSegment(
          value: _ValidationFilter.all,
          label: Text(l10n.validationFilterAll),
        ),
        ButtonSegment(
          value: _ValidationFilter.money,
          label: Text(l10n.validationFilterMoney),
        ),
        ButtonSegment(
          value: _ValidationFilter.text,
          label: Text(l10n.validationFilterText),
        ),
      ],
      selected: {filter},
      onSelectionChanged: (selected) => onChanged(selected.single),
      showSelectedIcon: false,
      style: const ButtonStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
    );
  }
}

/// Tumpukan kartu validasi: kartu teratas interaktif + dua samar di belakang.
class _ValidationStack extends StatefulWidget {
  const _ValidationStack({
    required this.detection,
    required this.queueBehind,
    required this.onMatch,
    required this.onMismatch,
    super.key,
  });

  final Detection detection;
  final List<Detection> queueBehind;
  final VoidCallback onMatch;
  final VoidCallback onMismatch;

  @override
  State<_ValidationStack> createState() => _ValidationStackState();
}

class _ValidationStackState extends State<_ValidationStack> {
  /// Arah geser aktif. Petunjuk mengambang di atas kartu (bukan di latar
  /// belakang) supaya label tidak tertutup kartu pada geseran awal.
  DismissDirection? _hintDirection;

  void _handleDragUpdate(DismissUpdateDetails details) {
    final direction = details.direction;
    final visible =
        details.progress > 0.01 &&
        (direction == DismissDirection.startToEnd ||
            direction == DismissDirection.endToStart);
    final next = visible ? direction : null;
    if (next == _hintDirection) return;
    setState(() => _hintDirection = next);
  }

  void _clearHint() {
    if (_hintDirection == null) return;
    setState(() => _hintDirection = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusColors = StatusColors.of(context);
    final detection = widget.detection;
    final queueBehind = widget.queueBehind;
    final onMatch = widget.onMatch;
    final onMismatch = widget.onMismatch;

    // Hanya area kartu yang di-Dismissible: saat digeser, tombol aksi dan
    // seluruh kerangka layar tetap diam — yang bergerak hanya tumpukan kartu.
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            DesignTokens.spacePage,
            DesignTokens.spaceMd,
            DesignTokens.spacePage,
            DesignTokens.spacePage,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - DesignTokens.spacePage * 2,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Dismissible(
                      key: ValueKey('swipe-${detection.id}'),
                      direction: DismissDirection.horizontal,
                      onUpdate: _handleDragUpdate,
                      background: _SwipeBackdrop(
                        alignment: Alignment.centerLeft,
                        icon: Icons.close_rounded,
                        palette: statusColors.bad,
                      ),
                      secondaryBackground: _SwipeBackdrop(
                        alignment: Alignment.centerRight,
                        icon: Icons.check_rounded,
                        palette: statusColors.ok,
                      ),
                      confirmDismiss: (direction) async {
                        _clearHint();
                        if (direction == DismissDirection.startToEnd) {
                          onMismatch();
                        } else {
                          onMatch();
                        }
                        return false;
                      },
                      child: Stack(
                        children: [
                          // Dua kartu samar di belakang: masing-masing
                          // terdorong 12 px ke bawah + menyempit, dan kartu
                          // depan diberi ruang bawah (Padding) supaya tepi
                          // kartu belakang benar-benar terlihat sebagai
                          // tumpukan — versi lama menaruhnya di belakang
                          // kartu opak sehingga tak pernah tampak.
                          for (var i = queueBehind.length - 1; i >= 0; i--)
                            Positioned(
                              top: 12.0 * (i + 1),
                              left: 12.0 * (i + 1),
                              right: 12.0 * (i + 1),
                              bottom: 12.0 * (queueBehind.length - 1 - i),
                              child: Opacity(
                                opacity: 0.85 - 0.3 * i,
                                child: const _GhostCard(),
                              ),
                            ),
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: 12.0 * queueBehind.length,
                            ),
                            child: _ValidationCard(detection: detection),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: DesignTokens.spaceMd,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: AnimatedSwitcher(
                          duration: DesignTokens.animationFast,
                          switchInCurve: DesignTokens.motionCurve,
                          switchOutCurve: DesignTokens.motionCurve,
                          child: _buildHint(l10n, statusColors),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    top: DesignTokens.spaceSection,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _DecisionButton(
                                tone: statusColors.ok,
                                icon: Icons.check_rounded,
                                title: l10n.validationMarkMatch,
                                caption: l10n.validationMatchCaption,
                                onPressed: onMatch,
                              ),
                            ),
                            const SizedBox(width: DesignTokens.spaceMd),
                            Expanded(
                              child: _DecisionButton(
                                tone: statusColors.bad,
                                icon: Icons.close_rounded,
                                title: l10n.validationMarkMismatch,
                                caption: l10n.validationMismatchCaption,
                                onPressed: onMismatch,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: DesignTokens.spaceMd),
                      _ValidationInfoNote(l10n: l10n),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHint(AppLocalizations l10n, StatusColors statusColors) {
    final direction = _hintDirection;
    if (direction == null) {
      return const SizedBox.shrink(key: ValueKey('validation-swipe-hint-none'));
    }
    final isMismatch = direction == DismissDirection.startToEnd;
    final palette = isMismatch ? statusColors.bad : statusColors.ok;
    return Center(
      key: ValueKey(
        isMismatch
            ? 'validation-swipe-hint-mismatch'
            : 'validation-swipe-hint-match',
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.spaceMd,
          vertical: DesignTokens.spaceSm,
        ),
        decoration: BoxDecoration(
          color: palette.container,
          borderRadius: BorderRadius.circular(DesignTokens.radiusBadge),
          border: Border.all(color: palette.content.withValues(alpha: 0.18)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isMismatch ? Icons.close_rounded : Icons.check_rounded,
              size: 18,
              color: palette.content,
            ),
            const SizedBox(width: DesignTokens.spaceSm),
            Text(
              isMismatch
                  ? l10n.validationMarkMismatch
                  : l10n.validationMarkMatch,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: palette.content,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Latar warna status saat kartu digeser. Labelnya sendiri tampil sebagai
/// petunjuk mengambang di atas kartu, jadi latar cukup ikon besar di sisi
/// yang terbuka — tidak ada teks yang tertutup kartu.
class _SwipeBackdrop extends StatelessWidget {
  const _SwipeBackdrop({
    required this.alignment,
    required this.icon,
    required this.palette,
  });

  final Alignment alignment;
  final IconData icon;
  final StatusPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spaceSection,
      ),
      decoration: BoxDecoration(
        color: palette.container,
        borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
      ),
      child: Icon(icon, size: 28, color: palette.content),
    );
  }
}

/// Kartu samar di belakang antrean — hanya tepinya yang terlihat.
class _GhostCard extends StatelessWidget {
  const _GhostCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
    );
  }
}

class _ValidationCard extends ConsumerWidget {
  const _ValidationCard({required this.detection});

  final Detection detection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isMoney = detection.type == DetectionType.money;
    final now = ref.watch(nowProvider)();
    final radius = BorderRadius.circular(DesignTokens.radiusCard);

    return Semantics(
      label: '${detection.displayLabel}, ${l10n.statusPending}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Foto terpisah dari kartu hasil, seperti mockup: kartu foto di atas,
          // kartu "Hasil Pembacaan" di bawahnya.
          DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: radius,
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: ValidationPhoto(
                deviceId: detection.deviceId,
                thumbnailId: detection.thumbnailId,
                detectionId: detection.id,
                semanticsLabel: detection.displayLabel,
                onOpenDetail: () =>
                    HistoryDetailPath(detection.id).push(context),
              ),
            ),
          ),
          const SizedBox(height: DesignTokens.spaceMd),
          Container(
            padding: const EdgeInsets.all(DesignTokens.spaceLg),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              borderRadius: radius,
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: ShapeDecoration(
                        color: colorScheme.secondaryContainer,
                        shape: const CircleBorder(),
                      ),
                      child: Icon(
                        isMoney
                            ? Icons.payments_rounded
                            : Icons.document_scanner_rounded,
                        size: 16,
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spaceSm),
                    Expanded(
                      child: Text(
                        l10n.validationReadingTitle,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      detection.deviceName,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                const SizedBox(height: DesignTokens.spaceMd),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        detection.displayLabel,
                        style: textTheme.headlineSmall?.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spaceSm),
                    _ConfidenceBox(
                      label: l10n.validationConfidenceLabel,
                      value: detection.confidence == null
                          ? '–'
                          : NumberFormatId.percentWithSign(
                              detection.confidence! * 100,
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignTokens.spaceMd),
                Divider(height: 1, color: colorScheme.outlineVariant),
                const SizedBox(height: DesignTokens.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: _ReadingMetric(
                        icon: Icons.straighten_rounded,
                        label: l10n.validationDistanceLabel,
                        value: detection.distanceCm == null
                            ? '–'
                            : '${detection.distanceCm} cm',
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spaceMd),
                    Expanded(
                      child: _ReadingMetric(
                        icon: Icons.schedule_rounded,
                        label: l10n.validationReadAtLabel,
                        value: RelativeTime.format(
                          detection.createdAt,
                          now,
                          l10n: l10n,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kotak keyakinan di kanan nilai bacaan (mockup: "Confidence 96%").
class _ConfidenceBox extends StatelessWidget {
  const _ConfidenceBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 76),
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spaceMd,
        vertical: DesignTokens.spaceSm,
      ),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(DesignTokens.radiusInput),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSecondaryContainer,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              color: colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Metrik kecil berlabel (jarak, waktu baca) di kartu hasil.
class _ReadingMetric extends StatelessWidget {
  const _ReadingMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: DesignTokens.spaceSm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tombol keputusan besar ala mockup: lingkaran ikon + judul + caption.
class _DecisionButton extends StatelessWidget {
  const _DecisionButton({
    required this.tone,
    required this.icon,
    required this.title,
    required this.caption,
    required this.onPressed,
  });

  final StatusPalette tone;
  final IconData icon;
  final String title;
  final String caption;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(DesignTokens.radiusCard);
    return Semantics(
      button: true,
      label: '$title, $caption',
      excludeSemantics: true,
      child: Material(
        color: tone.container,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.spaceSm,
              vertical: DesignTokens.spaceMd,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: ShapeDecoration(
                    color: Colors.white.withValues(alpha: 0.72),
                    shape: const CircleBorder(),
                  ),
                  child: Icon(icon, size: 26, color: tone.solid),
                ),
                const SizedBox(height: DesignTokens.spaceSm),
                Text(
                  title,
                  style: textTheme.labelLarge?.copyWith(
                    color: tone.content,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  caption,
                  style: textTheme.labelSmall?.copyWith(
                    color: tone.content.withValues(alpha: 0.82),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Catatan jujur di bawah tombol: validasi hanya menyimpan status, bukan
/// mengunggah ulang foto atau data baru.
class _ValidationInfoNote extends StatelessWidget {
  const _ValidationInfoNote({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(DesignTokens.spaceMd),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(DesignTokens.radiusInput),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: DesignTokens.spaceSm),
          Expanded(
            child: Text(
              l10n.validationInfoNote,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Antrean benar-benar habis — semua pembacaan sudah diperiksa.
class _EmptyQueue extends StatelessWidget {
  const _EmptyQueue({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return EmptyView(
      title: l10n.validationAllDoneTitle,
      message: l10n.validationAllDoneBody,
      icon: Icons.task_alt_rounded,
      action: FilledButton.tonalIcon(
        onPressed: () => const HistoryPath().go(context),
        icon: const Icon(Icons.history_rounded),
        label: Text(l10n.validationGoHistory),
      ),
    );
  }
}

/// Filter aktif kosong padahal kategori lain masih menunggu — pesan harus
/// jujur ("semua sudah selesai" di sini adalah bug lama), plus jalan keluar
/// satu ketuk: kembali ke Gabungan.
class _FilteredEmptyQueue extends StatelessWidget {
  const _FilteredEmptyQueue({
    required this.l10n,
    required this.waitingElsewhere,
    required this.onShowAll,
    super.key,
  });

  final AppLocalizations l10n;
  final int waitingElsewhere;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    return EmptyView(
      title: l10n.validationFilterEmptyTitle,
      message: l10n.validationFilterEmptyBody(waitingElsewhere),
      icon: Icons.filter_alt_off_rounded,
      action: FilledButton.tonalIcon(
        onPressed: onShowAll,
        icon: const Icon(Icons.visibility_rounded),
        label: Text(l10n.validationFilterShowAll),
      ),
    );
  }
}

/// Belum ada perangkat terhubung — tab Validasi tidak bisa mulai bekerja.
class _NoDeviceQueue extends StatelessWidget {
  const _NoDeviceQueue({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return EmptyView(
      title: l10n.validationNoDeviceTitle,
      message: l10n.validationNoDeviceBody,
      icon: Icons.link_off_rounded,
      action: FilledButton.tonalIcon(
        onPressed: () => const DevicesPath().go(context),
        icon: const Icon(Icons.devices_other_rounded),
        label: Text(l10n.validationNoDeviceAction),
      ),
    );
  }
}
