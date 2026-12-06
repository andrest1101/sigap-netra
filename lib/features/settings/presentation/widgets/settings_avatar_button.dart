import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Tombol Pengaturan di app bar empat tab akar.
///
/// Sejak v4.5 tombol ini memakai **glyph gear penuh**, bukan inisial pengguna.
/// Alasannya: satu ikon navigasi yang sama di semua tab lebih mudah dikenali
/// daripada huruf yang berubah per akun, dan identitas pemilik akun tetap
/// tampil lengkap di kartu akun pada layar Pengaturan. Lencana gear kecil
/// dihapus karena sudah tidak diperlukan.
///
/// Dua varian warna:
/// - bawaan (`onGradient: false`): lingkaran `primaryContainer` untuk app bar
///   terang seperti layar anak;
/// - `onGradient: true`: lingkaran putih transparan + gear putih untuk header
///   gradient violet di empat tab akar, sehingga satu bahasa dengan ikon aksi
///   lain (`HeaderActionBar`). Kontras putih di atas violet ≥4,5:1.
class SettingsAvatarButton extends StatelessWidget {
  const SettingsAvatarButton({super.key, this.onGradient = false});

  /// True bila tombol dirender di header gradient violet.
  final bool onGradient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    final circleColor = onGradient
        ? Colors.white.withValues(alpha: 0.16)
        : colorScheme.primaryContainer;
    final borderColor = onGradient
        ? Colors.white.withValues(alpha: 0.45)
        : colorScheme.outlineVariant;
    final iconColor = onGradient
        ? Colors.white
        : colorScheme.onPrimaryContainer;

    return IconButton(
      key: const ValueKey('settings-avatar'),
      onPressed: () => const SettingsPath().push(context),
      tooltip: l10n.settingsOpenTitle,
      style: IconButton.styleFrom(
        minimumSize: const Size(
          DesignTokens.minTouchTarget,
          DesignTokens.minTouchTarget,
        ),
        fixedSize: const Size(
          DesignTokens.minTouchTarget,
          DesignTokens.minTouchTarget,
        ),
        padding: EdgeInsets.zero,
      ),
      icon: ExcludeSemantics(
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: onGradient ? 1.5 : 1),
          ),
          child: Icon(Icons.settings_rounded, size: 20, color: iconColor),
        ),
      ),
    );
  }
}
