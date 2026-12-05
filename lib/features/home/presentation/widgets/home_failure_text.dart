import 'package:flutter/material.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/widgets/failure_message.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Pesan error siap tampil untuk widget Beranda.
///
/// Dipakai `HomeScreen` (error daftar perangkat) dan `RecentActivitySection`
/// (error stream pembacaan) supaya bahasa gagal tidak divergen.
String homeFailureText(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  if (error is AppFailure) return failureMessage(error, l10n);
  return l10n.stateErrorBody;
}
