import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/utils/relative_time.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/device_event.dart';

/// Satu kejadian pada log koneksi.
///
/// Ikon severity di kiri memberi isyarat bentuk (bukan hanya warna), chip
/// severity tetap ada sebagai teks supaya warna tidak pernah menjadi satu-
/// satunya pembeda. Kode mentah (`command_failed`, `wlan_disconnected`)
/// ditampilkan sebagai token monospace karena log ini memang layar diagnosis.
class EventTile extends StatelessWidget {
  const EventTile({required this.event, required this.now, super.key});

  final DeviceEvent event;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = _severityAccent(context, event.severity);
    final surface = Color.alphaBlend(
      accent.withValues(alpha: 0.06),
      colorScheme.surfaceContainerLow,
    );

    return Semantics(
      label:
          '${_severitySpoken(event.severity, l10n)}: ${event.message}, '
          '${RelativeTime.dateTime(event.createdAt)}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(DesignTokens.spaceMd),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _severityIcon(event.severity),
                size: 18,
                color: accent,
              ),
            ),
            const SizedBox(width: DesignTokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.message,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spaceXs),
                  Wrap(
                    spacing: DesignTokens.spaceSm,
                    runSpacing: DesignTokens.spaceXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusChip(
                        label: _severityLabel(event.severity, l10n),
                        tone: _severityTone(event.severity),
                        icon: _severityIcon(event.severity),
                        isDense: true,
                      ),
                      Text(
                        RelativeTime.format(event.createdAt, now, l10n: l10n),
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      _CodeToken(code: event.type),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Token kode mentah event: huruf kecil, monospace, latar tonal.
class _CodeToken extends StatelessWidget {
  const _CodeToken({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: ShapeDecoration(
        color: colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusBadge),
        ),
      ),
      child: Text(
        code,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontFamily: 'monospace',
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

String _severityLabel(EventSeverity severity, AppLocalizations l10n) {
  return switch (severity) {
    EventSeverity.info => l10n.eventsSeverityInfo,
    EventSeverity.warning => l10n.eventsSeverityWarning,
    EventSeverity.error => l10n.eventsSeverityError,
  };
}

String _severitySpoken(EventSeverity severity, AppLocalizations l10n) {
  return switch (severity) {
    EventSeverity.info => l10n.eventsSeverityInfo,
    EventSeverity.warning => l10n.statusWarning,
    EventSeverity.error => l10n.statusError,
  };
}

AppStatusTone _severityTone(EventSeverity severity) {
  return switch (severity) {
    EventSeverity.info => AppStatusTone.neutral,
    EventSeverity.warning => AppStatusTone.warn,
    EventSeverity.error => AppStatusTone.bad,
  };
}

IconData _severityIcon(EventSeverity severity) {
  return switch (severity) {
    EventSeverity.info => Icons.info_outline_rounded,
    EventSeverity.warning => Icons.warning_amber_rounded,
    EventSeverity.error => Icons.error_outline_rounded,
  };
}

Color _severityAccent(BuildContext context, EventSeverity severity) {
  final palette = StatusColors.of(context);
  return switch (severity) {
    EventSeverity.info => Theme.of(context).colorScheme.primary,
    EventSeverity.warning => palette.warn.solid,
    EventSeverity.error => palette.bad.solid,
  };
}
