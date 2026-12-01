import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigap_netra_app/core/constants/app_constants.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:sigap_netra_app/features/settings/presentation/providers/settings_providers.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

import '../../../helpers/app_fonts.dart';
import '../../../helpers/precache_logo.dart';

void main() {
  late SharedPreferences preferences;

  setUpAll(loadAppFonts);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  Future<void> pumpOnboarding(
    WidgetTester tester, {
    double textScale = 1.0,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: MaterialApp(
          locale: const Locale('id'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) {
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(textScaler: TextScaler.linear(textScale)),
                child: const OnboardingScreen(),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  group('OnboardingScreen', () {
    testWidgets('halaman pertama menampilkan judul dan tombol lewati', (
      tester,
    ) async {
      await pumpOnboarding(tester);

      expect(
        find.text('Kontrol Perangkat, Kapan Saja, di Mana Saja'),
        findsOneWidget,
      );
      expect(find.text('Lewati'), findsOneWidget);
      expect(find.text('Mulai sekarang'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tombol panah membawa ke halaman berikutnya', (tester) async {
      await pumpOnboarding(tester);

      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Pantau Status secara Real-Time'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Validasi & Kelola Lebih Lengkap'), findsOneWidget);
      expect(find.text('Mulai sekarang'), findsOneWidget);
    });

    testWidgets('lewati menyimpan status onboarding selesai', (tester) async {
      await pumpOnboarding(tester);

      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();

      expect(preferences.getBool(kOnboardingCompletedPrefsKey), isTrue);
    });

    testWidgets('mulai sekarang menyimpan status onboarding selesai', (
      tester,
    ) async {
      await pumpOnboarding(tester);

      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai sekarang'));
      await tester.pumpAndSettle();

      expect(preferences.getBool(kOnboardingCompletedPrefsKey), isTrue);
    });

    testWidgets('indikator halaman dibacakan screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpOnboarding(tester);

      expect(find.bySemanticsLabel('Halaman 1 dari 3'), findsOneWidget);

      semantics.dispose();
    });

    testWidgets('360x640 @1,3x tidak overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpOnboarding(tester, textScale: 1.3);

      expect(tester.takeException(), isNull);
      expect(find.text('Lewati'), findsOneWidget);
    });

    testWidgets('light: render halaman pertama di ponsel 390x844', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await precacheAsset(tester, kOnboardingIllustrationAssets[0]);

      await pumpOnboarding(tester);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(OnboardingScreen),
        matchesGoldenFile('../goldens/onboarding_light.png'),
      );
    });
  });
}
