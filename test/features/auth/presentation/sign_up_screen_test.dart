import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/features/auth/data/datasources/fake_auth_data_source.dart';
import 'package:sigap_netra_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:sigap_netra_app/features/auth/presentation/screens/sign_up_screen.dart';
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

  Future<void> pumpSignUp(WidgetTester tester, {double textScale = 1.0}) async {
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
                child: const SignUpScreen(),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Finder fields() => find.byType(TextField);

  Future<void> fill(
    WidgetTester tester,
    List<String> values, {
    bool skipEmptyName = true,
  }) async {
    for (var i = 0; i < values.length; i++) {
      if (skipEmptyName && i == 0 && values[i].isEmpty) continue;
      final field = fields().at(i);
      await tester.ensureVisible(field);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(field, values[i]);
    }
  }

  group('SignUpScreen', () {
    testWidgets('menampilkan halaman penuh dengan konteks akun pendamping', (
      tester,
    ) async {
      await pumpSignUp(tester);

      expect(find.byType(SignUpScreen), findsOneWidget);
      expect(find.text('AKUN PENDAMPING'), findsOneWidget);
      expect(find.text('Buat akun pendamping'), findsOneWidget);
      expect(find.text('Pantau perangkat'), findsOneWidget);
      expect(find.text('Validasi bacaan'), findsOneWidget);
      expect(find.text('Riwayat aman'), findsOneWidget);
      expect(find.text('DETAIL AKUN'), findsOneWidget);
      expect(find.text('Nama (opsional)'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Kata sandi'), findsOneWidget);
      expect(find.text('Konfirmasi kata sandi'), findsOneWidget);
      expect(find.text('Minimal 6 karakter.'), findsOneWidget);
      expect(find.text('Privasi tetap terjaga'), findsOneWidget);
      expect(find.text('Sudah punya akun?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('email salah format ditolak tanpa memanggil repository', (
      tester,
    ) async {
      await pumpSignUp(tester);
      await fill(tester, ['', 'bukan-email', 'rahasia123', 'rahasia123']);

      await tester.tap(find.text('Buat akun'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Format email tidak valid.'), findsOneWidget);
      expect(dataSource.currentUser, isNull);
    });

    testWidgets('konfirmasi kata sandi tidak cocok ditolak', (tester) async {
      await pumpSignUp(tester);
      await fill(tester, [
        'Budi',
        'budi@example.com',
        'rahasia123',
        'berbeda123',
      ]);

      await tester.tap(find.text('Buat akun'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Konfirmasi kata sandi tidak cocok.'), findsOneWidget);
      expect(dataSource.currentUser, isNull);
    });

    testWidgets('akun valid terdaftar lewat use case', (tester) async {
      await pumpSignUp(tester);
      await fill(tester, [
        'Budi',
        'budi@example.com',
        'rahasia123',
        'rahasia123',
      ]);

      await tester.tap(find.text('Buat akun'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(dataSource.currentUser?.email, 'budi@example.com');
    });

    testWidgets('360x640 @1,3x: CTA dan tautan Masuk tetap tercapai', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpSignUp(tester, textScale: 1.3);

      expect(tester.takeException(), isNull);
      final cta = find.text('Buat akun');
      await tester.ensureVisible(cta);
      await tester.pump(const Duration(milliseconds: 200));
      expect(cta, findsOneWidget);

      final signIn = find.text('Masuk');
      await tester.ensureVisible(signIn);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getRect(signIn).bottom, lessThanOrEqualTo(640));
    });

    testWidgets('light: render aktual di ponsel 390x844', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpSignUp(tester);
      expect(tester.takeException(), isNull);
      // Entrance StaggeredIn harus selesai sebelum golden dipotret.
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(SignUpScreen),
        matchesGoldenFile('../goldens/sign_up_light.png'),
      );
    });
  });
}
