import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Avatar Pengaturan di app bar empat tab akar.
///
/// Inisial pengguna (nama tampilan, lalu email) menjadi identitas yang selalu
/// terlihat; lencana gear kecil di sudut menegaskan bahwa avatar adalah pintu
/// Pengaturan. Dibuka via `push` agar tombol kembali punya stack untuk pulang.
///
/// Dua varian warna:
/// - bawaan (`onGradient: false`): lingkaran `primaryContainer` untuk app bar
///   terang seperti layar anak;
/// - `onGradient: true`: lingkaran putih transparan + isi putih untuk header
///   gradient violet di empat tab akar, sehingga satu bahasa dengan ikon aksi
///   lain (`HeaderActionBar`). Kontras isi putih di atas violet tetap ≥4,5:1.
class SettingsAvatarButton extends ConsumerWidget {
  const SettingsAvatarButton({super.key, this.onGradient = false});

  /// True bila tombol dirender di header gradient violet.
  final bool onGradient;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final initial = _initialFor(user?.displayName, user?.email);
    final colorScheme = Theme.of(context).colorScheme;

    // Varian gradient: putih tipis di atas violet terbaca sebagai satu keluarga
    // dengan ikon putih. Varian terang tetap memakai permukaan toned agar
    // avatar tidak menyatu dengan latar scaffold lavender.
    final circleColor = onGradient
        ? Colors.white.withValues(alpha: 0.16)
        : colorScheme.primaryContainer;
    final borderColor = onGradient
        ? Colors.white.withValues(alpha: 0.45)
        : colorScheme.outlineVariant;
    final contentColor = onGradient
        ? Colors.white
        : colorScheme.onPrimaryContainer;
    final badgeColor = onGradient ? Colors.white : colorScheme.surface;
    final badgeIconColor = onGradient
        ? BrandColors.headerViolet
        : colorScheme.onSurfaceVariant;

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
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: borderColor,
                  width: onGradient ? 1.5 : 1,
                ),
              ),
              child: initial == null
                  ? Icon(
                      Icons.person_outline_rounded,
                      size: 19,
                      color: contentColor,
                    )
                  : Text(
                      initial,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: contentColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            Positioned(
              right: -1,
              bottom: -1,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: onGradient ? badgeColor : borderColor,
                  ),
                ),
                child: Icon(
                  Icons.settings_rounded,
                  size: 9,
                  color: badgeIconColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Inisial aman untuk nama berhuruf non-ASCII (ambil code point pertama).
  static String? _initialFor(String? displayName, String? email) {
    final name = displayName?.trim() ?? '';
    final source = name.isNotEmpty ? name : email?.trim() ?? '';
    if (source.isEmpty) return null;
    return String.fromCharCode(source.runes.first).toUpperCase();
  }
}
