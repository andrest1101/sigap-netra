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

/// Antrean validasi — header ringkas dengan progres di chrome, filter
/// kategori bergaya segmented modern, dan kartu review horizontal yang
/// mengintip ke samping. Swipe hanya menavigasi antrean; keputusan validasi
/// hanya dikirim lewat tombol Cocok/Tidak cocok yang eksplisit.
///
/// Area antrean punya tiga empty state jujur: belum ada perangkat, antrean
/// habis, atau filter sedang kosong.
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
    final visibleQueue = filtered.take(20).toList(growable: false);
    final clamped = visibleQueue.isEmpty
        ? 0
        : _index.clamp(0, visibleQueue.length - 1);
    // Urutan state: loading/error dulu (data belum pasti), lalu "belum ada
    // perangkat", baru antrean — supaya pesan "semua selesai" tidak pernah
    // muncul sebelum data termuat atau saat perangkat belum terhubung.
    final hasData = pendingAsync.hasValue;

    return LargeTitleScaffold(
      title: l10n.validationTitle,
      headerTitle: Text(
        l10n.validationTitle,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      // Progres antrean tinggal di chrome header (subjudul "1 dari N" + garis
      // tipis di tepi bawah), bukan menempel di kartu. Disembunyikan saat
      // antrean kosong agar tidak ada klaim angka yang menyesatkan.
      subtitle: visibleQueue.isEmpty
          ? null
          : l10n.validationProgressValue(clamped + 1, visibleQueue.length),
      headerProgress: visibleQueue.isEmpty
          ? null
          : (clamped + 1) / visibleQueue.length,
      gradientHeader: true,
      actions: const [SimulationBadge(), SettingsAvatarButton()],
      // Body memakai `Expanded` (carousel mengisi sisa layar), jadi wajib
      // `fillRemaining` agar constraint vertikal terbatas.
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
                      filtered: visibleQueue,
                      clamped: clamped,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  /// Isi area antrean: kartu review atau salah satu empty state. Semua
  /// cabang diberi key agar [AnimatedSwitcher] menganimasikan pergantian.
  Widget _buildQueue({
    required AppLocalizations l10n,
    required List<Detection> pending,
    required List<Detection> filtered,
    required int clamped,
  }) {
    if (filtered.isNotEmpty) {
      return _ValidationCarousel(
        key: ValueKey('review-${_filter.name}'),
        detections: filtered,
        initialIndex: clamped,
        onPageChanged: (index) => setState(() => _index = index),
        onMatch: (detection) => _decide(detection, ValidationStatus.match),
        onMismatch: (detection) =>
            _decide(detection, ValidationStatus.mismatch),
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

/// Filter kategori bergaya segmented modern: satu track pil dengan thumb
/// putih yang meluncur ke segmen aktif, ikon + label sebaris. Bukan chip
/// mengambang dan bukan kotak bergaris, supaya terasa ringan seperti mockup.
class _FilterSegmented extends StatelessWidget {
  const _FilterSegmented({required this.filter, required this.onChanged});

  final _ValidationFilter filter;
  final ValueChanged<_ValidationFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          fit: StackFit.expand,
          children: [
            AnimatedAlign(
              alignment: switch (filter) {
                _ValidationFilter.all => Alignment.centerLeft,
                _ValidationFilter.money => Alignment.center,
                _ValidationFilter.text => Alignment.centerRight,
              },
              duration: DesignTokens.animationMedium,
              curve: DesignTokens.motionCurve,
              child: Container(
                width: constraints.maxWidth / 3,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: DesignTokens.softShadow,
                ),
              ),
            ),
            Row(
              children: [
                _segment(
                  context,
                  _ValidationFilter.all,
                  l10n.validationFilterAll,
                  Icons.grid_view_rounded,
                ),
                _segment(
                  context,
                  _ValidationFilter.money,
                  l10n.validationFilterMoney,
                  Icons.payments_rounded,
                ),
                _segment(
                  context,
                  _ValidationFilter.text,
                  l10n.validationFilterText,
                  Icons.text_snippet_rounded,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    _ValidationFilter value,
    String label,
    IconData icon,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final active = filter == value;
    final foreground = active ? scheme.primary : scheme.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => onChanged(value),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DesignTokens.spaceXs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: foreground),
                  const SizedBox(width: 6),
                  Flexible(
                    // Label tetap utuh saat teks sistem 1,3x: mengecil
                    // proporsional, bukan terpotong elipsis.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: foreground,
                              fontWeight: active
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ValidationCarousel extends StatefulWidget {
  const _ValidationCarousel({
    required this.detections,
    required this.initialIndex,
    required this.onPageChanged,
    required this.onMatch,
    required this.onMismatch,
    super.key,
  });

  final List<Detection> detections;
  final int initialIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<Detection> onMatch;
  final ValueChanged<Detection> onMismatch;

  @override
  State<_ValidationCarousel> createState() => _ValidationCarouselState();
}

class _ValidationCarouselState extends State<_ValidationCarousel> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
    // < 1 supaya tepi kartu berikutnya mengintip dan swipe dua arah terbaca
    // tanpa baris petunjuk tambahan.
    viewportFraction: 0.94,
  );
  late int _currentIndex = widget.initialIndex;

  @override
  void didUpdateWidget(covariant _ValidationCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final lastIndex = widget.detections.length - 1;
    final safeCurrent = _currentIndex.clamp(0, lastIndex);
    if (safeCurrent != _currentIndex) {
      _currentIndex = safeCurrent;
    }
    if (oldWidget.initialIndex != widget.initialIndex &&
        _controller.hasClients) {
      final page = _controller.page?.round() ?? -1;
      if (page != widget.initialIndex) {
        _controller.jumpToPage(widget.initialIndex);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = StatusColors.of(context);
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final active = widget.detections[_currentIndex];
    return Column(
      children: [
        Expanded(
          child: Semantics(
            // Petunjuk geser untuk screen reader; pengguna visual mendapat
            // isyarat yang sama dari tepi kartu berikutnya yang mengintip.
            hint: l10n.validationBrowseHint,
            child: Padding(
              // Kartu aktif **dipusatkan**: sisa viewport dibagi rata di kiri
              // dan kanan (padEnds: true), jadi di layar lebar pun kartu tidak
              // menempel ke tepi kiri seperti sebelumnya.
              padding: const EdgeInsets.symmetric(
                horizontal: DesignTokens.spaceLg,
              ),
              child: PageView.builder(
                key: const ValueKey('validation-reading-carousel'),
                controller: _controller,
                itemCount: widget.detections.length,
                padEnds: true,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                  widget.onPageChanged(index);
                },
                physics: const PageScrollPhysics(),
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.spaceXs,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        vertical: DesignTokens.spaceMd,
                      ),
                      child: ConstrainedBox(
                        // Kartu pendek duduk di tengah area antrean; kartu
                        // tinggi (teks 1,3x) tetap bisa digulir.
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - 24).clamp(
                            0.0,
                            double.infinity,
                          ),
                        ),
                        child: Center(
                          child: _ValidationCard(
                            key: ValueKey(
                              'validation-card-${widget.detections[index].id}',
                            ),
                            detection: widget.detections[index],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Dock keputusan ringkas: dua pil 52 dp, bukan kartu besar yang
        // memakan separuh layar. Catatan info pindah ke kaki kartu.
        Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          padding: const EdgeInsets.fromLTRB(
            DesignTokens.spacePage,
            DesignTokens.spaceMd,
            DesignTokens.spacePage,
            DesignTokens.spacePage,
          ),
          child: Row(
            children: [
              Expanded(
                child: _DecisionButton(
                  tone: colors.ok,
                  filled: true,
                  icon: Icons.check_rounded,
                  label: l10n.validationMarkMatch,
                  onPressed: () => widget.onMatch(active),
                ),
              ),
              const SizedBox(width: DesignTokens.spaceMd),
              Expanded(
                child: _DecisionButton(
                  tone: colors.bad,
                  filled: false,
                  icon: Icons.close_rounded,
                  label: l10n.validationMarkMismatch,
                  onPressed: () => widget.onMismatch(active),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ValidationCard extends ConsumerWidget {
  const _ValidationCard({required this.detection, super.key});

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
      child: Container(
        // Satu lembar kartu: foto + deskripsi bergeser bersama saat swipe.
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLowest,
          borderRadius: radius,
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ValidationPhoto(
              deviceId: detection.deviceId,
              thumbnailId: detection.thumbnailId,
              detectionId: detection.id,
              semanticsLabel: detection.displayLabel,
              onOpenDetail: () => HistoryDetailPath(detection.id).push(context),
            ),
            Padding(
              padding: const EdgeInsets.all(DesignTokens.spaceLg),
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
                  const SizedBox(height: DesignTokens.spaceMd),
                  // Catatan jujur ikut kartu (bukan chrome tetap): validasi
                  // hanya menyimpan status, tidak mengunggah data baru.
                  _ValidationInfoNote(l10n: l10n),
                ],
              ),
            ),
          ],
        ),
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

/// Tombol keputusan ringkas: pil 52 dp, ikon + label sebaris.
///
/// Varian `filled` dipakai untuk "Cocok" (`ok.solid`), varian outlined untuk
/// "Tidak cocok" (`bad.solid`). Tinggi sengaja dijaga 52 dp supaya dock aksi
/// tidak mendominasi layar seperti kartu besar versi sebelumnya.
class _DecisionButton extends StatelessWidget {
  const _DecisionButton({
    required this.tone,
    required this.icon,
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  final StatusPalette tone;
  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final background = filled ? tone.solid : Colors.transparent;
    final foreground = filled ? Colors.white : tone.solid;
    final shape = StadiumBorder(
      side: filled
          ? BorderSide.none
          : BorderSide(color: tone.solid, width: 1.5),
    );
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: shape,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onPressed,
          child: SizedBox(
            height: 52,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: foreground),
                const SizedBox(width: DesignTokens.spaceSm),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: textTheme.labelLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

/// Catatan jujur di kaki kartu: validasi hanya menyimpan status, bukan
/// mengunggah ulang foto atau data baru.
class _ValidationInfoNote extends StatelessWidget {
  const _ValidationInfoNote({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 14,
          color: colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: DesignTokens.spaceSm),
        Expanded(
          child: Text(
            l10n.validationInfoNote,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
        ),
      ],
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
