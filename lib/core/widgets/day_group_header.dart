import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../utils/relative_time.dart';
import '../../l10n/generated/app_localizations.dart';

/// Kepala kelompok harian untuk daftar log/riwayat.
///
/// "Hari ini" dan "Kemarin" memakai kunci l10n yang sudah ada di Riwayat;
/// hari lain memakai tanggal absolut pendek. Header hanya label visual —
/// pembaca layar membacanya sebagai header, bukan item daftar.
class DayGroupHeader extends StatelessWidget {
  const DayGroupHeader({required this.day, required this.now, super.key});

  final DateTime day;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = DateTime(now.year, now.month, now.day);
    final difference = today.difference(day).inDays;
    final label = switch (difference) {
      0 => l10n.historyToday,
      1 => l10n.historyYesterday,
      _ => RelativeTime.date(day),
    };

    return Padding(
      padding: const EdgeInsets.only(
        top: DesignTokens.spaceMd,
        bottom: DesignTokens.spaceXs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
