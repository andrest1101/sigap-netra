import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigap_netra_app/core/constants/app_constants.dart';
import 'package:sigap_netra_app/core/constants/demo_ids.dart';
import 'package:sigap_netra_app/core/router/app_router.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/features/auth/data/datasources/fake_auth_data_source.dart';
import 'package:sigap_netra_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:sigap_netra_app/features/devices/presentation/providers/devices_providers.dart';
import 'package:sigap_netra_app/features/settings/presentation/providers/settings_providers.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

import '../helpers/fake_app_graph.dart';

void main() {
  testWidgets(
    'Buka kontrol dari Log membuka Kontrol top-level lalu kembali ke Log',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        kOnboardingCompletedPrefsKey: true,
      });
      final preferences = await SharedPreferences.getInstance();
      final auth = FakeAuthDataSource();
      addTearDown(auth.dispose);
      await auth.signInWithEmail(
        email: 'pendamping@example.com',
        password: 'rahasia',
      );

      final graph = FakeAppGraph();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepositoryImpl(auth),
          ),
          deviceRepositoryProvider.overrideWithValue(DemoDeviceRepository()),
          // Test navigasi tidak butuh detak konektivitas; timer periodiknya
          // akan tertinggal setelah widget tree dilepas.
          tickProvider.overrideWith((ref) => const Stream<int>.empty()),
          ...graph.overrides,
        ],
      );
      addTearDown(container.dispose);

      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          // Consumer meniru `App`: router di-watch dari widget tree, bukan
          // hanya dibaca sekali, supaya langganan auth di dalamnya tetap aktif.
          child: Consumer(
            builder: (context, ref, _) {
              final router = ref.watch(appRouterProvider);
              return MaterialApp.router(
                locale: const Locale('id'),
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                theme: AppTheme.light(),
                routerConfig: router,
              );
            },
          ),
        ),
      );
      await settle(tester);

      final router = container.read(appRouterProvider);
      addTearDown(router.dispose);

      // Meniru jalur nyata: Log di-push di atas shell (bukan go), sehingga
      // shell tetap ada di stack saat Kontrol dibuka. Inilah kombinasi yang
      // dulu memicu assertion page key ganda.
      router.push('/pengaturan/koneksi/$kDemoDeviceId');
      await settle(tester);

      expect(find.text('Koneksi & kontrol'), findsOneWidget);

      await tester.tap(find.text('Kontrol jarak jauh'));
      await settle(tester);

      await tester.tap(find.text('Buka kontrol').first);
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Aksi cepat'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Koneksi & kontrol'), findsOneWidget);

      // Lepas widget tree sebelum test berakhir agar provider autoDispose
      // (tick konektivitas) membatalkan Timer-nya.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}

/// Pump beberapa frame tetap, bukan `pumpAndSettle`: layar di bawah route
/// aktif bisa punya animasi berulang sehingga never-settle.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
