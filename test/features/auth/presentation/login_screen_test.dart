import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigap_netra_app/core/constants/app_constants.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/features/auth/data/datasources/fake_auth_data_source.dart';
import 'package:sigap_netra_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:sigap_netra_app/features/auth/presentation/screens/login_screen.dart';
import 'package:sigap_netra_app/features/auth/presentation/widgets/sign_up_sheet.dart';
import 'package:sigap_netra_app/features/settings/domain/entities/data_source.dart';
import 'package:sigap_netra_app/features/settings/presentation/providers/settings_providers.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

import '../../../helpers/app_fonts.dart';
import '../../../helpers/precache_logo.dart';

/// Widget test layar masuk baru: hero, validasi, sheet daftar, tamu.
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

  Future<void> pumpLogin(
    WidgetTester tester, {
    DataSourceSelection selection = const DataSourceSelection.firebase(),
    double textScale = 1.0,
    double bottomInset = 0,
  }) async {
    // Hero memuat mark merek + foto device (aset) — precache agar golden
    // menampilkan isi sebenarnya, bukan kotak kosong.
    await precacheLogoMark(tester);
    await precacheAsset(tester, kAuthDeviceHeroAsset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepositoryImpl(dataSource),
          ),
          dataSourceSelectionProvider.overrideWithValue(selection),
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
                data: media.copyWith(
                  textScaler: TextScaler.linear(textScale),
                  padding: media.padding.copyWith(bottom: bottomInset),
                  viewPadding: media.viewPadding.copyWith(bottom: bottomInset),
                ),
                child: const LoginScreen(),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Konten login tinggi (hero + form + tombol) melebihi viewport test
  /// 800x600 — scroll dulu agar target terlihat sebelum di-tap.
  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(finder);
  }

  group('LoginScreen', () {
    testWidgets('menampilkan hero, form, Google, tamu, dan link daftar', (
      tester,
    ) async {
      await pumpLogin(tester);

      expect(find.text('SIGAP-NETRA'), findsOneWidget);
      expect(find.text('Selamat datang kembali'), findsNothing);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Kata sandi'), findsOneWidget);
      expect(find.text('Masuk dengan email'), findsOneWidget);
      expect(find.text('Masuk dengan Google'), findsOneWidget);
      expect(find.text('Lanjutkan sebagai tamu'), findsOneWidget);
      expect(find.text('Daftar'), findsOneWidget);
      // Logo Google resmi (aset), bukan ikon Material g_mobiledata.
      // `OutlinedButton.icon` merender tipe internal (bukan OutlinedButton)
      // dan `cacheWidth` membungkus provider dalam ResizeImage — cocokkan
      // lewat nama aset pada provider di dalamnya.
      final logo = find.byWidgetPredicate((w) {
        if (w is! Image) return false;
        final provider = w.image;
        if (provider is ResizeImage) {
          return '${provider.imageProvider}'.contains('google_g_logo');
        }
        return '$provider'.contains('google_g_logo');
      });
      expect(logo, findsOneWidget);
      expect(find.byIcon(Icons.g_mobiledata), findsNothing);
      // Data live: tidak ada blok mode simulasi.
      expect(find.text('Mode simulasi aktif'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('mode simulasi dijelaskan sebelum pengguna masuk', (
      tester,
    ) async {
      await pumpLogin(
        tester,
        selection: const DataSourceSelection.simulation(
          SimulationReason.developerMode,
        ),
      );

      expect(find.text('Mode simulasi aktif'), findsOneWidget);
      expect(
        find.text(
          'Masuk dengan email apa pun; akun ini hanya tersimpan di perangkat.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Mode pengembang dinyalakan di Pengaturan.'),
        findsOneWidget,
      );
    });

    testWidgets('email yang diingat terisi otomatis', (tester) async {
      SharedPreferences.setMockInitialValues({
        kRememberedLoginEmailPrefsKey: 'pendamping@example.com',
      });
      preferences = await SharedPreferences.getInstance();

      await pumpLogin(tester);

      final fields = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();
      expect(fields.first.controller?.text, 'pendamping@example.com');
    });

    testWidgets('tautan lupa kata sandi membuka layar reset', (tester) async {
      await pumpLogin(tester);

      await tapVisible(tester, find.text('Lupa kata sandi?'));
      await tester.pumpAndSettle();

      expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
      expect(find.text('Kirim tautan reset'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('email salah format menampilkan error validasi', (
      tester,
    ) async {
      await pumpLogin(tester);

      await tester.enterText(find.byType(TextField).first, 'bukan-email');
      await tester.enterText(find.byType(TextField).at(1), 'rahasia123');
      await tapVisible(tester, find.text('Masuk dengan email'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Format email tidak valid.'), findsOneWidget);
      expect(dataSource.currentUser, isNull);
    });

    testWidgets('link Daftar membuka sheet pendaftaran', (tester) async {
      await pumpLogin(tester);

      await tapVisible(tester, find.text('Daftar'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Buat akun'), findsWidgets);
      expect(find.text('Konfirmasi kata sandi'), findsOneWidget);
    });

    Finder sheetFields() => find.descendant(
      of: find.byType(SignUpSheet),
      matching: find.byType(TextField),
    );

    Future<void> fillSheet(WidgetTester tester, List<String> values) async {
      final fields = sheetFields();
      for (var i = 0; i < values.length; i++) {
        await tester.ensureVisible(fields.at(i));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.enterText(fields.at(i), values[i]);
      }
    }

    testWidgets('sheet menolak konfirmasi tidak cocok', (tester) async {
      await pumpLogin(tester);
      await tapVisible(tester, find.text('Daftar'));
      await tester.pump(const Duration(milliseconds: 500));

      await fillSheet(tester, [
        '',
        'baru@example.com',
        'rahasia123',
        'berbeda123',
      ]);
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Buat akun'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Konfirmasi kata sandi tidak cocok.'), findsOneWidget);
      expect(dataSource.currentUser, isNull);
    });

    testWidgets('sheet mendaftarkan akun valid', (tester) async {
      await pumpLogin(tester);
      await tapVisible(tester, find.text('Daftar'));
      await tester.pump(const Duration(milliseconds: 500));

      await fillSheet(tester, [
        'Budi',
        'budi@example.com',
        'rahasia123',
        'rahasia123',
      ]);
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Buat akun'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(dataSource.currentUser?.email, 'budi@example.com');
    });

    testWidgets('tamu masuk tanpa kredensial', (tester) async {
      await pumpLogin(tester);

      await tapVisible(tester, find.text('Lanjutkan sebagai tamu'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(dataSource.currentUser, isNotNull);
      expect(dataSource.currentUser?.email, isNull);
    });

    testWidgets('360x640 @1,3x: CTA dan Daftar tetap dapat dicapai', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpLogin(tester, textScale: 1.3, bottomInset: 24);

      expect(tester.takeException(), isNull);
      expect(find.text('Masuk dengan email'), findsOneWidget);

      final signUp = find.text('Daftar');
      await tester.ensureVisible(signUp);
      await tester.pump(const Duration(milliseconds: 300));

      // SafeArea 24 dp + padding bawah 32 dp: tautan berhenti di atas area
      // navigation bar, bukan terpotong olehnya.
      expect(tester.getRect(signUp).bottom, lessThanOrEqualTo(640 - 24));

      await tester.tap(signUp);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Buat akun'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('390x844 @1,3x: tautan daftar tidak terpotong', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpLogin(tester, textScale: 1.3);

      expect(tester.takeException(), isNull);
      final signUp = find.text('Daftar');
      await tester.ensureVisible(signUp);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getRect(signUp).bottom, lessThanOrEqualTo(844));
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('360x640 @2,0x: CTA dan Daftar tetap dapat dicapai', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpLogin(tester, textScale: 2.0, bottomInset: 24);

      expect(tester.takeException(), isNull);
      final signUp = find.text('Daftar');
      await tester.ensureVisible(signUp);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getRect(signUp).bottom, lessThanOrEqualTo(640 - 24));
      expect(tester.takeException(), isNull);
    });

    testWidgets('light: render aktual di ponsel 390x844', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpLogin(tester);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(LoginScreen),
        matchesGoldenFile('../goldens/login_light.png'),
      );
    });
  });
}
