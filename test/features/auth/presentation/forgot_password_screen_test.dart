import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/features/auth/data/datasources/fake_auth_data_source.dart';
import 'package:sigap_netra_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:sigap_netra_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:sigap_netra_app/features/settings/presentation/providers/settings_providers.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

import '../../../helpers/app_fonts.dart';

void main() {
  late FakeAuthDataSource dataSource;
  late SharedPreferences preferences;

  setUpAll(loadAppFonts);
  setUp(() async {
    dataSource = FakeAuthDataSource();
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });
  tearDown(() => dataSource.dispose());

  Future<void> pumpForgot(
    WidgetTester tester, {
    String? initialEmail,
    double textScale = 1.0,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepositoryImpl(dataSource),
          ),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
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
                child: ForgotPasswordScreen(initialEmail: initialEmail),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  group('ForgotPasswordScreen', () {
    testWidgets('menampilkan judul, field email, dan tombol kirim', (
      tester,
    ) async {
      await pumpForgot(tester);

      expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Kirim tautan reset'), findsOneWidget);
      expect(find.text('Kembali ke login'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('email dari layar masuk terisi otomatis', (tester) async {
      await pumpForgot(tester, initialEmail: 'pendamping@example.com');

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller?.text, 'pendamping@example.com');
    });

    testWidgets('email salah format ditolak tanpa memanggil repository', (
      tester,
    ) async {
      await pumpForgot(tester);

      await tester.enterText(find.byType(TextField), 'bukan-email');
      await tester.tap(find.text('Kirim tautan reset'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Format email tidak valid.'), findsOneWidget);
      expect(dataSource.lastPasswordResetEmail, isNull);
    });

    testWidgets('email valid menampilkan panel tautan terkirim', (
      tester,
    ) async {
      await pumpForgot(tester);

      await tester.enterText(find.byType(TextField), 'pendamping@example.com');
      await tester.tap(find.text('Kirim tautan reset'));
      await tester.pump(const Duration(milliseconds: 400));

      expect(dataSource.lastPasswordResetEmail, 'pendamping@example.com');
      expect(find.text('Tautan reset dikirim'), findsOneWidget);
      expect(find.text('Kirim ulang tautan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('360x640 @1,3x tidak overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpForgot(tester, textScale: 1.3);

      expect(tester.takeException(), isNull);
      final cta = find.text('Kirim tautan reset');
      await tester.ensureVisible(cta);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Kirim tautan reset'), findsOneWidget);
    });

    testWidgets('lencana kunci menempel pada ilustrasi, bukan tepi layar', (
      tester,
    ) async {
      await pumpForgot(tester);

      // Regresi: `Positioned` dulu relatif terhadap lebar kolom penuh, jadi
      // lencana amber mengambang jauh di kanan. Sekarang bingkai ilustrasi
      // 132 dp, sehingga jarak pusat lencana ke pusat amplop tetap dekat.
      final badge = tester.getCenter(find.byIcon(Icons.lock_reset_rounded));
      final art = tester.getCenter(
        find.byIcon(Icons.mark_email_unread_rounded),
      );
      expect((badge - art).distance, lessThan(70));
    });

    testWidgets('light: render aktual di ponsel 390x844', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpForgot(tester);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(ForgotPasswordScreen),
        matchesGoldenFile('../goldens/forgot_password_light.png'),
      );
    });
  });
}
