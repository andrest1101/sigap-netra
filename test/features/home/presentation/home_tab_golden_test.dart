import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/constants/app_constants.dart';
import 'package:sigap_netra_app/core/constants/demo_ids.dart';
import 'package:sigap_netra_app/core/entities/cached_snapshot.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/core/theme/design_tokens.dart';
import 'package:sigap_netra_app/core/time/now_provider.dart';
import 'package:sigap_netra_app/features/auth/domain/entities/app_user.dart';
import 'package:sigap_netra_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:sigap_netra_app/features/devices/domain/entities/device.dart';
import 'package:sigap_netra_app/features/devices/domain/repositories/device_repository.dart';
import 'package:sigap_netra_app/features/devices/presentation/providers/devices_providers.dart';
import 'package:sigap_netra_app/features/home/presentation/home_screen.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

import '../../../helpers/app_fonts.dart';
import '../../../helpers/fake_app_graph.dart';
import '../../../helpers/golden_clock.dart';
import '../../../helpers/precache_logo.dart';

/// Beranda v4 memakai aset produk SIGAP-NETRA [kHeroGlassesAsset] sebagai hero.

/// Repository tiruan: satu perangkat online, baterai 82.
class _FakeDeviceRepository implements DeviceRepository {
  _FakeDeviceRepository();

  final StreamController<List<Device>> _controller =
      StreamController<List<Device>>.broadcast();

  @override
  Stream<CachedSnapshot<List<Device>>> watchMyDevices({required String uid}) {
    return Stream<CachedSnapshot<List<Device>>>.multi((controller) {
      final sub = _controller.stream.listen(
        (devices) => controller.add(CachedSnapshot(devices)),
      );
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Stream<CachedSnapshot<Device?>> watchDevice(String deviceId) =>
      _controller.stream.map(
        (devices) => CachedSnapshot(
          devices.where((d) => d.deviceId == deviceId).firstOrNull,
        ),
      );

  void emit(List<Device> devices) => _controller.add(devices);

  Future<void> close() => _controller.close();
}

/// Golden tab Beranda (terang): Hero + widget bersama [BatteryRing].
///
/// Regression: ring baterai Beranda pernah dibuat terpisah dari ring
/// tab Perangkat sehingga gaya/rasio divergen.
void main() {
  late _FakeDeviceRepository repository;

  setUpAll(loadAppFonts);
  setUp(() => repository = _FakeDeviceRepository());
  tearDown(() => repository.close());

  Future<void> pumpHome(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    // Golden ponsel: 390x844 adalah ukuran acuan Android, bukan kanvas
    // 800x600 yang menyembunyikan masalah kepadatan.
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // Hero memuat mark merek + foto kacamata — precache agar golden menampilkan
    // aset nyata, bukan kotak kosong dari dekode di luar fake-async.
    await precacheLogoMark(tester);
    await precacheAsset(tester, kHeroGlassesAsset);
    final graph = FakeAppGraph(now: goldenNow);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          nowProvider.overrideWithValue(() => goldenNow),
          deviceRepositoryProvider.overrideWithValue(repository),
          currentUserProvider.overrideWithValue(
            const AppUser(uid: 'user-1', email: 'user@example.com'),
          ),
          ...graph.overrides,
        ],
        child: MaterialApp(
          locale: const Locale('id'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(),
          home: const HomeScreen(),
        ),
      ),
    );
  }

  Future<void> pumpFrames(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(seconds: 16));
  }

  Device device() => Device(
    deviceId: kDemoDeviceId,
    name: 'Kacamata Cerdas',
    connectivity: DeviceConnectivity.online,
    lastSeen: goldenNow,
    batteryPct: 82,
  );

  group('Golden tab Beranda', () {
    testWidgets('light: render aktual v4 (header + KPI + hero kacamata)', (
      tester,
    ) async {
      await pumpHome(tester);
      repository.emit([device()]);
      await pumpFrames(tester);

      expect(tester.takeException(), isNull);
      // Kartu status ringkas: nama perangkat + label koneksi nyata.
      expect(find.text('Kacamata Cerdas'), findsOneWidget);
      expect(find.text('Perangkat Terhubung'), findsOneWidget);
      // Kartu status menampilkan persen baterai ringkas.
      expect(find.text('82%'), findsOneWidget);
      // v4: tiga KPI + hero ilustrasi menggantikan ring akurasi besar.
      expect(find.text('Kecocokan'), findsOneWidget);
      expect(find.text('Selamat Datang!'), findsOneWidget);

      await expectLater(
        find.byType(HomeScreen),
        matchesGoldenFile('../goldens/home_tab_light.png'),
      );
    });

    testWidgets('tablet: konten dibatasi maxContentWidth', (tester) async {
      await pumpHome(tester, size: const Size(800, 1280));
      repository.emit([device()]);
      await pumpFrames(tester);

      expect(tester.takeException(), isNull);
      // Satu kolom terbaca, bukan melebar mengikuti lebar tablet.
      expect(
        tester.getSize(find.byType(DeviceHeroCard)).width,
        lessThanOrEqualTo(DesignTokens.maxContentWidth),
      );

      await expectLater(
        find.byType(HomeScreen),
        matchesGoldenFile('../goldens/home_tablet_light.png'),
      );
    });
  });
}
