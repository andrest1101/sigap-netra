import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/mask_email.dart';
import '../../../../core/widgets/back_app_bar.dart';
import '../../../../core/widgets/confirm_sheet.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/logo_mark.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/staggered_in.dart';
import '../../../../core/widgets/state_entrance.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../domain/entities/data_source.dart';
import '../providers/settings_providers.dart';

/// Layar Pengaturan — identitas visual v4.
///
/// Dibuka lewat avatar (bukan tab). Komposisi ulang:
/// - hero akun bergradient violet dengan avatar inisial, identitas tersamar,
///   dan tombol Keluar;
/// - tiga kartu preferensi (Privasi, Notifikasi, Lanjutan) dengan saklar
///   berjudul + keterangan menyatu, bukan catatan terpisah yang berjauhan;
/// - kartu Tentang berisi mark produk, tagline, dan versi;
/// - lebar konten dibatasi [DesignTokens.maxContentWidth] agar di tablet tidak
///   melebar sampai tepi layar.
///
/// Tidak ada pemilih tema: aplikasi terang-saja (keputusan produk 2026-10-18).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: BackAppBar(
        title: Text(l10n.settingsTitle),
        fallbackRoute: AppRoutes.home,
      ),
      // SafeArea bawah wajib: pada Android edge-to-edge, body Scaffold dapat
      // berada di belakang navigation bar sistem. Tanpa inset ini baris
      // "Tentang / versi" tertutup meski sudah digulir sampai bawah.
      body: ContentWidth(
        child: StateEntrance(
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: DesignTokens.spaceLg),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                DesignTokens.spacePage,
                DesignTokens.spaceMd,
                DesignTokens.spacePage,
                DesignTokens.spaceSection,
              ),
              children: [
                const StaggeredIn(index: 0, child: _AccountHero()),
                StaggeredIn(
                  index: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader.inset(
                        title: l10n.settingsPrivacyTitle,
                        icon: Icons.shield_outlined,
                      ),
                      const _PrivacySection(),
                    ],
                  ),
                ),
                StaggeredIn(
                  index: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader.inset(
                        title: l10n.settingsNotificationsTitle,
                        icon: Icons.notifications_none_rounded,
                      ),
                      const _NotificationsSection(),
                    ],
                  ),
                ),
                StaggeredIn(
                  index: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader.inset(
                        title: l10n.settingsAdvancedTitle,
                        icon: Icons.tune_rounded,
                      ),
                      const _AdvancedSection(),
                    ],
                  ),
                ),
                StaggeredIn(
                  index: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader.inset(
                        title: l10n.settingsAboutTitle,
                        icon: Icons.info_outline_rounded,
                      ),
                      const _AboutSection(),
                    ],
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

/// Kotak ikon leading bernada untuk baris Pengaturan.
///
/// Kotak 40 dp dengan radius 12 dp (bukan lingkaran generik) memberi bobot
/// visual yang sama dengan ikon aksi di Detail perangkat dan Kontrol.
class _SettingsLeading extends StatelessWidget {
  const _SettingsLeading({required this.icon, this.tone});

  final IconData icon;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = tone ?? colorScheme.onSurfaceVariant;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(DesignTokens.spaceMd),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

const EdgeInsets _settingsTilePadding = EdgeInsets.symmetric(
  horizontal: DesignTokens.spaceLg,
  vertical: DesignTokens.spaceSm,
);

/// Catatan penjelas di dalam kartu seksi.
class _SettingsNoteLine extends StatelessWidget {
  const _SettingsNoteLine({required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DesignTokens.spaceLg,
        DesignTokens.spaceSm,
        DesignTokens.spaceLg,
        DesignTokens.spaceLg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: DesignTokens.spaceSm),
          ],
          Expanded(
            child: Text(
              text,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacySection extends ConsumerWidget {
  const _PrivacySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final uploads = ref.watch(uploadThumbnailsPrivacyProvider);

    return SectionCard(
      divide: true,
      dividerIndent: DesignTokens.spaceLg,
      children: [
        SwitchListTile(
          contentPadding: _settingsTilePadding,
          secondary: const _SettingsLeading(icon: Icons.photo_library_outlined),
          title: Text(l10n.settingsUploadThumbnails),
          subtitle: Text(l10n.settingsUploadThumbnailsBody),
          value: uploads,
          onChanged: (value) async {
            if (value) {
              final accepted = await ConsentSheet.show(
                context,
                title: l10n.settingsUploadThumbnailsConsentTitle,
                message: l10n.settingsUploadThumbnailsConsentBody,
                acceptLabel: l10n.commonYes,
              );
              if (accepted) {
                await ref
                    .read(uploadThumbnailsPrivacyProvider.notifier)
                    .set(true);
              }
            } else {
              await ref
                  .read(uploadThumbnailsPrivacyProvider.notifier)
                  .set(false);
            }
          },
        ),
        _SettingsNoteLine(
          icon: Icons.schedule_rounded,
          text: l10n.settingsRetentionBody,
        ),
      ],
    );
  }
}

class _NotificationsSection extends ConsumerWidget {
  const _NotificationsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(detectionNotificationsEnabledProvider);

    return SectionCard(
      divide: true,
      dividerIndent: DesignTokens.spaceLg,
      children: [
        SwitchListTile(
          contentPadding: _settingsTilePadding,
          secondary: const _SettingsLeading(
            icon: Icons.notifications_active_outlined,
          ),
          title: Text(l10n.settingsDetectionNotifications),
          subtitle: Text(l10n.settingsDetectionNotificationsBody),
          value: enabled,
          onChanged: (value) async {
            if (!value) {
              await ref
                  .read(detectionNotificationsEnabledProvider.notifier)
                  .set(false);
              return;
            }

            final granted = await _requestPermission(ref);
            if (!context.mounted) return;
            if (!granted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.settingsDetectionNotificationsDenied),
                ),
              );
              return;
            }

            await ref
                .read(detectionNotificationsEnabledProvider.notifier)
                .set(true);
          },
        ),
        _SettingsNoteLine(
          icon: Icons.schedule_rounded,
          text: l10n.settingsDetectionNotificationsNote,
        ),
      ],
    );
  }

  Future<bool> _requestPermission(WidgetRef ref) async {
    try {
      return await ref.read(notificationGatewayProvider).requestPermission();
    } catch (_) {
      return false;
    }
  }
}

class _AdvancedSection extends ConsumerWidget {
  const _AdvancedSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final developerMode = ref.watch(developerModeProvider);
    // Sumber data dibaca dari hasil resolusi `main.dart`, bukan disimpulkan
    // dari toggle: build tanpa Firebase tetap simulasi walau toggle mati.
    final selection = ref.watch(dataSourceSelectionProvider);

    return SectionCard(
      divide: true,
      dividerIndent: DesignTokens.spaceLg,
      children: [
        SwitchListTile(
          contentPadding: _settingsTilePadding,
          secondary: _SettingsLeading(
            icon: Icons.science_outlined,
            tone: colorScheme.primary,
          ),
          title: Text(l10n.settingsDeveloperMode),
          subtitle: Text(l10n.settingsDeveloperModeBody),
          value: developerMode,
          onChanged: (_) => ref.read(developerModeProvider.notifier).toggle(),
        ),
        ListTile(
          contentPadding: _settingsTilePadding,
          leading: _SettingsLeading(
            icon: selection.isSimulation
                ? Icons.science_outlined
                : Icons.cloud_done_outlined,
            tone: selection.isSimulation
                ? colorScheme.tertiary
                : colorScheme.primary,
          ),
          title: Text(l10n.settingsSourceTitle),
          subtitle: Text(switch (selection.simulationReason) {
            SimulationReason.developerMode =>
              l10n.settingsSourceSimulationDeveloperMode,
            SimulationReason.firebaseUnavailable =>
              l10n.settingsSourceSimulationFirebaseUnavailable,
            null => l10n.settingsSourceLive,
          }),
        ),
        _SettingsNoteLine(
          icon: Icons.restart_alt_rounded,
          text: l10n.settingsAppliesAfterRestart,
        ),
      ],
    );
  }
}

/// Hero akun di puncak Pengaturan.
///
/// Gradient violet yang sama dengan header empat tab akar membuat Pengaturan
/// terasa bagian dari aplikasi, bukan layar generik. Identitas tetap tersamar
/// (email di-mask) dan tombol Keluar berada di dalam kartu agar satu tempat
/// untuk semua hal akun.
class _AccountHero extends ConsumerWidget {
  const _AccountHero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final currentUser = ref.watch(currentUserProvider);
    final email = currentUser?.email ?? '';
    final displayName = currentUser?.displayName?.trim() ?? '';
    // Identitas utama: nama tampilan bila ada (pendaftaran / Google),
    // lalu email tersamar, lalu UID untuk tamu anonim.
    final identity = displayName.isNotEmpty
        ? displayName
        : currentUser == null
        ? l10n.settingsSignedOutAsGuest
        : email.isNotEmpty
        ? maskEmail(email)
        : currentUser.uid;
    final secondary = displayName.isNotEmpty && email.isNotEmpty
        ? maskEmail(email)
        : null;
    final initialSource = displayName.isNotEmpty ? displayName : email;
    final initial = initialSource.isNotEmpty
        ? initialSource[0].toUpperCase()
        : '?';
    const onHero = Colors.white;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [BrandColors.headerViolet, BrandColors.headerVioletLight],
        ),
        borderRadius: BorderRadius.circular(DesignTokens.radiusHero),
        boxShadow: DesignTokens.softShadow,
      ),
      child: Stack(
        children: [
          Positioned(
            top: -46,
            right: -32,
            child: _HeroRing(size: 148, opacity: 0.10),
          ),
          Positioned(
            bottom: -58,
            right: 42,
            child: _HeroRing(size: 112, opacity: 0.08),
          ),
          Padding(
            padding: const EdgeInsets.all(DesignTokens.spacePage),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.42),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        initial,
                        style: textTheme.headlineSmall?.copyWith(
                          color: onHero,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: DesignTokens.spaceLg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.settingsAccountTitle.toUpperCase(),
                            style: textTheme.labelSmall?.copyWith(
                              color: onHero.withValues(alpha: 0.78),
                              letterSpacing: DesignTokens.letterSpacingLabel,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.spaceXs),
                          Text(
                            identity,
                            style: textTheme.titleLarge?.copyWith(
                              color: onHero,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (secondary != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              secondary,
                              style: textTheme.bodySmall?.copyWith(
                                color: onHero.withValues(alpha: 0.78),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (currentUser != null) ...[
                  const SizedBox(height: DesignTokens.spaceLg),
                  Divider(height: 1, color: onHero.withValues(alpha: 0.18)),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirmed = await ConfirmSheet.show(
                          context,
                          title: l10n.settingsSignOutConfirmTitle,
                          message: l10n.settingsSignOutConfirmBody,
                          confirmLabel: l10n.loginSignOut,
                        );
                        if (confirmed && context.mounted) {
                          await ref.read(signOutProvider).call();
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: onHero,
                        side: BorderSide(color: onHero.withValues(alpha: 0.55)),
                        shape: const StadiumBorder(),
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(
                          horizontal: DesignTokens.spaceLg,
                        ),
                      ),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: Text(l10n.loginSignOut),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cincin dekoratif lensa di hero akun.
class _HeroRing extends StatelessWidget {
  const _HeroRing({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: opacity),
            width: 18,
          ),
        ),
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SectionCard(
      children: [
        Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceLg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LogoMark(size: 48, semanticsLabel: l10n.appTitle),
              const SizedBox(width: DesignTokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appTitle,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.settingsAboutTagline,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: DesignTokens.spaceSm),
                    Row(
                      children: [
                        Text(
                          l10n.settingsVersion,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: DesignTokens.spaceXs),
                        // Satu-satunya sumber versi tampil. Disarankan
                        // `package_info_plus` agar selalu sinkron dengan
                        // pubspec (perlu persetujuan package sesuai AGENTS.md).
                        Text(
                          kAppVersionDisplay,
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
