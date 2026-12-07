import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/time/now_provider.dart';
import '../../../../core/utils/motion_policy.dart';
import '../../../../core/utils/number_format_id.dart';
import '../../../../core/utils/relative_time.dart';
import '../../../../core/widgets/confirm_sheet.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/failure_message.dart';
import '../../../../core/widgets/large_title_scaffold.dart';
import '../../../../core/widgets/motion_switcher.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/pressable_surface.dart';
import '../../../../core/widgets/segmented_track.dart';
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
    final dataFromCache =
        deviceId != null &&
        ref.watch(pendingDetectionsFromCacheProvider(deviceId));

    return LargeTitleScaffold(
      title: l10n.validationTitle,
      // Caption header selalu ada supaya tinggi header tidak berubah saat
      // antrean muncul/hilang: progres "1 dari N" saat ada antrean, dan
      // pengingat netral saat antrean kosong/memuat.
      subtitle: visibleQueue.isEmpty
          ? l10n.validationHeaderSubtitle
          : l10n.validationProgressValue(clamped + 1, visibleQueue.length),
      // Progres antrean tinggal di chrome header (garis tipis di tepi bawah),
      // bukan menempel di kartu. Garis hanya tampil saat ada antrean nyata.
      headerProgress: visibleQueue.isEmpty
          ? null
          : (clamped + 1) / visibleQueue.length,
      notice: dataFromCache ? const OfflineBanner() : null,
      actions: const [
        SimulationBadge(),
        SettingsAvatarButton(onGradient: true),
      ],
      // Body memakai `Expanded` (carousel mengisi sisa layar), jadi wajib
      // `fillRemaining` agar constraint vertikal terbatas.
      fillRemaining: true,
      body: ContentWidth(
        child: !hasData
            ? pendingAsync.hasError
                  ? ErrorView(
                      message: _messageFor(context, pendingAsync.error!),
                      onRetry: () => ref.invalidate(
                        rawPendingDetectionsProvider(deviceId!),
                      ),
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
                    child: SegmentedTrack<_ValidationFilter>(
                      options: [
                        SegmentedTrackOption(
                          value: _ValidationFilter.all,
                          label: l10n.validationFilterAll,
                          icon: Icons.grid_view_rounded,
                        ),
                        SegmentedTrackOption(
                          value: _ValidationFilter.money,
                          label: l10n.validationFilterMoney,
                          icon: Icons.payments_rounded,
                        ),
                        SegmentedTrackOption(
                          value: _ValidationFilter.text,
                          label: l10n.validationFilterText,
                          icon: Icons.text_snippet_rounded,
                        ),
                      ],
                      selected: _filter,
                      onChanged: (value) => setState(() {
                        _filter = value;
                        _index = 0;
                      }),
                    ),
                  ),
                  Expanded(
                    child: MotionSwitcher(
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
  late int _currentIndex = widget.initialIndex;

  @override
  void didUpdateWidget(covariant _ValidationCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final lastIndex = widget.detections.length - 1;
    final safeCurrent = _currentIndex.clamp(0, lastIndex);
    if (safeCurrent != _currentIndex) {
      _currentIndex = safeCurrent;
    }
    if (oldWidget.initialIndex != widget.initialIndex) {
      _currentIndex = widget.initialIndex.clamp(0, lastIndex);
    }
  }

  void _goTo(int index) {
    final next = index.clamp(0, widget.detections.length - 1);
    if (next == _currentIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = next);
    widget.onPageChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = StatusColors.of(context);
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final active = widget.detections[_currentIndex];
    final canGoBack = _currentIndex > 0;
    final canGoNext = _currentIndex < widget.detections.length - 1;
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.spacePage,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: DesignTokens.spaceSm,
                ),
                child: ConstrainedBox(
                  // Kartu pendek duduk di tengah area antrean; kartu tinggi
                  // (teks 1,3x) tetap bisa digulir.
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 16).clamp(
                      0.0,
                      double.infinity,
                    ),
                  ),
                  child: Center(
                    child: Semantics(
                      // Petunjuk navigasi antrean untuk screen reader.
                      hint: l10n.validationBrowseHint,
                      child: _ValidationCard(
                        key: ValueKey('validation-card-${active.id}'),
                        detection: active,
                        photo: _ReadingPhoto(
                          detection: active,
                          canGoBack: canGoBack,
                          canGoNext: canGoNext,
                          onBack: () => _goTo(_currentIndex - 1),
                          onNext: () => _goTo(_currentIndex + 1),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Dock keputusan ringkas: dua pil 48 dp, bukan kartu besar yang
        // memakan separuh layar. Catatan info tetap di kaki kartu.
        Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          padding: const EdgeInsets.fromLTRB(
            DesignTokens.spacePage,
            DesignTokens.spaceSm,
            DesignTokens.spacePage,
            DesignTokens.spaceMd,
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

/// Foto aktif + navigasi antrean.
///
/// Navigasi memakai tombol panah eksplisit, bukan swipe horizontal: drag
/// vertikal untuk membaca kartu penuh harus selalu menang, dan tombol panah
/// tetap jelas bagi pengguna visual maupun pembaca layar. Perpindahan kartu
/// memakai fade + skala tipis (Reduce Motion: tanpa transformasi).
class _ReadingPhoto extends StatelessWidget {
  const _ReadingPhoto({
    required this.detection,
    required this.canGoBack,
    required this.canGoNext,
    required this.onBack,
    required this.onNext,
  });

  final Detection detection;
  final bool canGoBack;
  final bool canGoNext;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final duration = MotionPolicy.duration(
      context,
      DesignTokens.animationMedium,
    );
    final curve = MotionPolicy.curve(context);
    return Stack(
      children: [
        AnimatedSwitcher(
          duration: duration,
          switchInCurve: curve,
          switchOutCurve: curve,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.985, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: ValidationPhoto(
            key: ValueKey('validation-photo-${detection.id}'),
            deviceId: detection.deviceId,
            thumbnailId: detection.thumbnailId,
            detectionId: detection.id,
            semanticsLabel: detection.displayLabel,
            onOpenDetail: () => HistoryDetailPath(detection.id).push(context),
          ),
        ),
        if (canGoBack)
          Positioned(
            left: DesignTokens.spaceSm,
            top: 0,
            bottom: 0,
            child: Center(
              child: _QueueArrow(
                key: const ValueKey('validation-previous-reading'),
                icon: Icons.chevron_left_rounded,
                tooltip: l10n.validationPreviousReading,
                onPressed: onBack,
              ),
            ),
          ),
        if (canGoNext)
          Positioned(
            right: DesignTokens.spaceSm,
            top: 0,
            bottom: 0,
            child: Center(
              child: _QueueArrow(
                key: const ValueKey('validation-next-reading'),
                icon: Icons.chevron_right_rounded,
                tooltip: l10n.validationNextReading,
                onPressed: onNext,
              ),
            ),
          ),
      ],
    );
  }
}

/// Tombol panah antrean di atas foto: 48 dp, latar putih, ikon indigo.
class _QueueArrow extends StatelessWidget {
  const _QueueArrow({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.white.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon),
        iconSize: 22,
        color: colorScheme.primary,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      ),
    );
  }
}

class _ValidationCard extends ConsumerWidget {
  const _ValidationCard({
    required this.detection,
    required this.photo,
    super.key,
  });

  final Detection detection;

  /// Area foto yang bisa digeser horizontal (antrean). Badan kartu di
  /// bawahnya tidak ikut menjadi permukaan swipe.
  final Widget photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isMoney = detection.type == DetectionType.money;
    final now = ref.watch(nowProvider)();
    final radius = BorderRadius.circular(DesignTokens.radiusCard);

    // U6: jalur normal/1,3x memakai Row agar tampilan & golden tidak berubah.
    // Di 2,0x, judul + nama perangkat tidak muat sebaris — Wrap memindahkan
    // nama perangkat ke baris berikutnya, bukan memotongnya dengan ellipsis.
    // scale(16) mengembalikan ukuran terskala (~16), bukan faktor — bagi 16
    // dulu agar perbandingan 1,5x benar pada skala normal maupun 2,0x.
    final textScaleFactor = MediaQuery.textScalerOf(context).scale(16) / 16;
    final wrappedHeader = textScaleFactor > 1.5;
    final categoryBadge = Container(
      width: 28,
      height: 28,
      decoration: ShapeDecoration(
        color: colorScheme.secondaryContainer,
        shape: const CircleBorder(),
      ),
      child: Icon(
        isMoney ? Icons.payments_rounded : Icons.document_scanner_rounded,
        size: 16,
        color: colorScheme.onSecondaryContainer,
      ),
    );
    final readingTitle = Text(
      l10n.validationReadingTitle,
      style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    final deviceLabel = Text(
      detection.deviceName,
      style: textTheme.labelSmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );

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
            photo,
            Padding(
              padding: const EdgeInsets.all(DesignTokens.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (wrappedHeader)
                    Wrap(
                      spacing: DesignTokens.spaceSm,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [categoryBadge, readingTitle, deviceLabel],
                    )
                  else
                    Row(
                      children: [
                        categoryBadge,
                        const SizedBox(width: DesignTokens.spaceSm),
                        Expanded(child: readingTitle),
                        deviceLabel,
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

/// Tombol keputusan ringkas: pil 48 dp, ikon + label sebaris.
///
/// Varian `filled` dipakai untuk "Cocok" (`ok.solid`), varian outlined untuk
/// "Tidak cocok" (`bad.solid`). Tinggi 48 dp adalah target sentuh minimum dan
/// menjaga dock aksi tetap ramping agar kartu review punya ruang pandang.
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
        child: PressableSurface(
          customBorder: const StadiumBorder(),
          pressedScale: 0.97,
          onTap: onPressed,
          child: SizedBox(
            height: 48,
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
