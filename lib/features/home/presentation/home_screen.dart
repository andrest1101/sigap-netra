import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/time/now_provider.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/large_title_scaffold.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/staggered_in.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../devices/presentation/providers/devices_providers.dart';
import '../../monitoring/presentation/providers/monitoring_providers.dart';
import '../../settings/presentation/widgets/settings_avatar_button.dart';
import '../../settings/presentation/widgets/simulation_badge.dart';
import 'widgets/home_failure_text.dart';
import 'widgets/home_hero_kpi.dart';
import 'widgets/home_recent_activity.dart';
import 'widgets/home_states.dart';
import 'widgets/home_status_cards.dart';

// API publik tetap di satu pintu: test dan router mengimpor file ini saja.
export 'widgets/home_failure_text.dart';
export 'widgets/home_hero_kpi.dart';
export 'widgets/home_recent_activity.dart';
export 'widgets/home_states.dart';
export 'widgets/home_status_cards.dart';

/// Layar Beranda — identitas visual v4 (mockup SIGAP-NETRA).
///
/// Komposisi mengikuti mockup: header ungu tetap → kartu status perangkat →
/// hero salam + ilustrasi kacamata → tiga KPI → aktivitas terbaru. Tidak ada
/// query Firestore di file ini; semuanya lewat provider. Widget detail ada di
/// `presentation/widgets/`.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final devices = ref.watch(myDevicesProvider);
    final primaryDeviceId = ref.watch(primaryDeviceIdProvider);
    // Data cache ditandai per stream: perangkat (status online) dan pembacaan
    // (aktivitas/KPI). Salah satunya dari cache sudah cukup untuk memperingatkan.
    final dataFromCache =
        ref.watch(devicesFromCacheProvider) ||
        (primaryDeviceId != null &&
            ref.watch(
              latestDetectionsFromCacheProvider((
                deviceId: primaryDeviceId,
                limit: 100,
              )),
            ));

    return LargeTitleScaffold(
      title: l10n.homeTitle,
      // Tagline brand mengisi caption header. Selain mengikuti mockup, caption
      // yang selalu ada membuat tinggi header sama dengan tiga tab lain
      // sehingga konten tidak melompat saat berpindah tab.
      tagline: l10n.homeHeaderTagline,
      notice: dataFromCache ? const OfflineBanner() : null,
      actions: const [
        SimulationBadge(),
        SettingsAvatarButton(onGradient: true),
      ],
      body: devices.when(
        loading: () => const HomeLoading(),
        error: (error, _) => ErrorView(
          message: homeFailureText(context, error),
          // Stream mentah yang harus dibuat ulang. Meng-invalidate provider
          // turunan saja akan memakai kembali error/subscription lama.
          onRetry: () => ref.invalidate(rawDevicesProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return NoDeviceState(l10n: l10n);
          }
          final device = list.first;
          final now = ref.watch(nowProvider)();
          // Tablet/landscape: konten tetap satu kolom yang terbaca, bukan
          // melebar sampai 1000 dp. Di ponsel batas ini tidak berpengaruh.
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: DesignTokens.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spacePage,
                      DesignTokens.spaceMd,
                      DesignTokens.spacePage,
                      0,
                    ),
                    child: StaggeredIn(
                      child: DeviceHeroCard(device: device, now: now),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spacePage,
                      DesignTokens.spaceLg,
                      DesignTokens.spacePage,
                      0,
                    ),
                    child: StaggeredIn(
                      index: 1,
                      child: const WelcomeHeroCard(),
                    ),
                  ),
                  HomeKpiRow(devices: list),
                  const RecentActivitySection(),
                  const SizedBox(height: DesignTokens.spaceXxl),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
