import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/constants/demo_ids.dart';
import 'package:sigap_netra_app/core/entities/cached_snapshot.dart';
import 'package:sigap_netra_app/core/errors/app_failure.dart';
import 'package:sigap_netra_app/features/auth/domain/entities/app_user.dart';
import 'package:sigap_netra_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:sigap_netra_app/features/devices/domain/entities/device.dart';
import 'package:sigap_netra_app/features/devices/domain/repositories/device_repository.dart';
import 'package:sigap_netra_app/features/devices/presentation/providers/devices_providers.dart';
import 'package:sigap_netra_app/features/home/presentation/home_screen.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

import '../../../helpers/fake_app_graph.dart';

/// Repository tiruan dengan kendali atas state tiap skenario test.
class FakeDeviceRepository implements DeviceRepository {
  FakeDeviceRepository();

  final StreamController<List<Device>> _controller =
      StreamController<List<Device>>.broadcast();

  Object? errorToEmit;

  @override
  Stream<CachedSnapshot<List<Device>>> watchMyDevices({required String uid}) {
    final error = errorToEmit;
    if (error != null) {
      return Stream<CachedSnapshot<List<Device>>>.error(error);
    }
    return Stream<CachedSnapshot<List<Device>>>.multi((controller) {
      final subscription = _controller.stream.listen(
        (devices) => controller.add(CachedSnapshot(devices)),
      );
      controller.onCancel = subscription.cancel;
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

void main() {
  late FakeDeviceRepository repository;

  setUp(() => repository = FakeDeviceRepository());
  tearDown(() => repository.close());

  Future<void> pumpHome(WidgetTester tester, {double textScale = 1.0}) async {
    final graph = FakeAppGraph();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceRepositoryProvider.overrideWithValue(repository),
          // Daftar perangkat membutuhkan UID (filter keanggotaan), jadi test
          // mem-pump sebagai pengguna yang sudah masuk.
          currentUserProvider.overrideWithValue(
            const AppUser(uid: 'user-1', email: 'user@example.com'),
          ),
          ...graph.overrides,
        ],
        child: MaterialApp(
          locale: const Locale('id'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: textScale == 1.0
              ? const HomeScreen()
              // Text scale sistem 1,3x (batas dukungan spec) diuji lewat
              // MediaQuery override — bukan parameter test yang fiktif.
              : Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(textScale)),
                    child: const HomeScreen(),
                  ),
                ),
        ),
      ),
    );
  }

  // Skeleton memakai animasi berulang, jadi `pumpAndSettle` tidak pernah
  // selesai selama state loading. Karena itu setiap transisi dipompa secara
  // eksplisit. Pump terakhir melewati tick konektivitas 15 detik supaya timer
  // periodic sempat fire — tanpanya binding protes ada timer pending saat
  // finalisasi tree (flutter_test `!timersPending`).
  Future<void> pumpFrames(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(seconds: 16));
  }

  group('Beranda', () {
    testWidgets('tanpa pengguna yang masuk menampilkan empty state', (
      tester,
    ) async {
      final graph = FakeAppGraph();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            deviceRepositoryProvider.overrideWithValue(repository),
            currentUserProvider.overrideWithValue(null),
            ...graph.overrides,
          ],
          child: const MaterialApp(
            locale: Locale('id'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: HomeScreen(),
          ),
        ),
      );
      await pumpFrames(tester);

      expect(find.text('Belum ada perangkat'), findsOneWidget);
    });

    testWidgets('menampilkan skeleton saat memuat', (tester) async {
      await pumpHome(tester);
      await pumpFrames(tester);

      // Konten belum tampil karena data belum pernah datang.
      expect(find.text('Menunggu'), findsNothing);
      expect(find.text('Belum ada perangkat'), findsNothing);
    });

    testWidgets('menampilkan empty state saat tidak ada perangkat', (
      tester,
    ) async {
      await pumpHome(tester);
      repository.emit([]);
      await pumpFrames(tester);

      expect(find.text('Belum ada perangkat'), findsOneWidget);
      expect(find.text('Tambah perangkat'), findsOneWidget);
    });

    testWidgets('menampilkan error dengan aksi coba lagi', (tester) async {
      repository.errorToEmit = const NetworkUnavailableFailure();
      await pumpHome(tester);
      await pumpFrames(tester);

      expect(find.text('Terjadi kesalahan'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(
        find.text('Layanan tidak dapat dihubungi saat ini.'),
        findsOneWidget,
      );
    });

    testWidgets('error dari kode Firebase dipetakan ke pesan ramah', (
      tester,
    ) async {
      repository.errorToEmit = const QuotaExceededFailure();
      await pumpHome(tester);
      await pumpFrames(tester);

      expect(
        find.text('Kuota layanan habis. Coba lagi nanti.'),
        findsOneWidget,
      );
    });

    testWidgets('menampilkan status perangkat, hero, KPI, dan aktivitas', (
      tester,
    ) async {
      await pumpHome(tester);
      repository.emit([
        Device(
          deviceId: kDemoDeviceId,
          name: 'Kacamata Cerdas',
          connectivity: DeviceConnectivity.online,
          // lastSeen segar: konektivitas dihitung ulang vs jam nyata.
          lastSeen: DateTime.now(),
          batteryPct: 82,
        ),
      ]);
      await pumpFrames(tester);

      // Kartu status ringkas mockup.
      expect(find.text('Perangkat Terhubung'), findsOneWidget);
      expect(find.text('Kacamata Cerdas'), findsOneWidget);
      expect(find.text('82%'), findsOneWidget);

      // Hero salam + ilustrasi kacamata.
      expect(find.text('Selamat Datang!'), findsOneWidget);
      expect(
        find.text(
          'Pantau perangkat SIGAP-NETRA secara real-time dari mana saja.',
        ),
        findsOneWidget,
      );

      // Tiga KPI dengan caption jujur untuk angka sampel.
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('dari sampel terbaru'), findsOneWidget);
      expect(find.text('Kecocokan'), findsOneWidget);
      expect(find.text('dari 121 validasi'), findsOneWidget);

      // Aktivitas terbaru + waktu terakhir aktif di kartu status. Banner
      // status bawah sudah dihapus karena menduplikasi kartu status.
      expect(find.text('Aktivitas terbaru'), findsOneWidget);
      expect(find.text('Lihat semua'), findsOneWidget);
      expect(find.textContaining('Terakhir aktif'), findsOneWidget);
    });

    testWidgets('hero tablet: teks salam tidak tertimpa ilustrasi', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpHome(tester);
      repository.emit([
        Device(
          deviceId: kDemoDeviceId,
          name: 'Kacamata Cerdas',
          connectivity: DeviceConnectivity.online,
          lastSeen: DateTime.now(),
          batteryPct: 82,
        ),
      ]);
      await pumpFrames(tester);

      final greeting = find.text(
        'Pantau perangkat SIGAP-NETRA secara real-time dari mana saja.',
      );
      final glasses = find.descendant(
        of: find.byType(WelcomeHeroCard),
        matching: find.byType(Image),
      );
      expect(greeting, findsOneWidget);
      expect(glasses, findsOneWidget);

      // Regresi: `Transform.scale` 1,2 memperlebar ilustrasi melewati
      // kolomnya sehingga badan teks tertimpa gambar kacamata. Rect teks dan
      // rect gambar tidak boleh beririsan pada lebar tablet.
      final textRect = tester.getRect(greeting);
      final imageRect = tester.getRect(glasses);
      expect(textRect.overlaps(imageRect), isFalse);

      // Ilustrasi juga tetap berada di dalam kartu hero (tidak meluber).
      final heroRect = tester.getRect(find.byType(WelcomeHeroCard));
      expect(heroRect.contains(imageRect.topLeft), isTrue);
      expect(heroRect.contains(imageRect.bottomRight), isTrue);
    });

    testWidgets('perangkat terputus menampilkan status merah', (tester) async {
      await pumpHome(tester);
      repository.emit([
        Device(
          deviceId: kDemoDeviceId,
          name: 'Kacamata Cerdas 2',
          connectivity: DeviceConnectivity.offline,
          // Status akhir dihitung ulang dari lastSeen, jadi test harus
          // memberi nilai yang benar-benar sudah melewati ambang 90 detik.
          lastSeen: DateTime(2026, 10, 8, 6),
        ),
      ]);
      await pumpFrames(tester);

      expect(find.text('Perangkat Terputus'), findsOneWidget);
      expect(find.textContaining('Terakhir aktif'), findsOneWidget);
    });

    testWidgets('nama perangkat di kartu status memakai onSurface', (
      tester,
    ) async {
      final now = DateTime(2026, 10, 8, 12);
      await pumpHome(tester);
      repository.emit([
        Device(
          deviceId: kDemoDeviceId,
          name: 'Kacamata Cerdas',
          connectivity: DeviceConnectivity.online,
          lastSeen: now,
        ),
      ]);
      await pumpFrames(tester);

      final cardName = find.descendant(
        of: find.byType(DeviceHeroCard),
        matching: find.text('Kacamata Cerdas'),
      );
      expect(cardName, findsOneWidget);
      final context = tester.element(cardName);
      final scheme = Theme.of(context).colorScheme;
      final text = tester.widget<Text>(cardName);
      // Kartu status berlatar permukaan terang: teks wajib onSurface, bukan
      // onPrimaryContainer seperti hero v3.
      expect(text.style?.color, scheme.onSurface);
    });

    testWidgets('tetap muat pada text scale 1,3x', (tester) async {
      await pumpHome(tester, textScale: 1.3);
      repository.emit([
        Device(
          deviceId: kDemoDeviceId,
          name: 'Kacamata Cerdas',
          connectivity: DeviceConnectivity.online,
          lastSeen: DateTime.now(),
          batteryPct: 82,
        ),
      ]);
      await pumpFrames(tester);

      // RenderFlex overflow dilaporkan sebagai exception di widget test:
      // kartu status, hero, dan KPI wajib tetap utuh di 1,3x.
      expect(tester.takeException(), isNull);
      expect(find.text('Perangkat Terhubung'), findsOneWidget);
      expect(find.text('Kecocokan'), findsOneWidget);
      expect(find.textContaining('Terakhir aktif'), findsOneWidget);
    });

    testWidgets('tetap muat pada text scale 2,0x', (tester) async {
      await pumpHome(tester, textScale: 2.0);
      repository.emit([
        Device(
          deviceId: kDemoDeviceId,
          name: 'Kacamata Cerdas',
          connectivity: DeviceConnectivity.online,
          lastSeen: DateTime.now(),
          batteryPct: 82,
        ),
      ]);
      await pumpFrames(tester);

      // U6: perbesar teks tanpa menyembunyikannya — kartu status, hero, dan
      // KPI harus bebas RenderFlex overflow pada 2,0x.
      expect(tester.takeException(), isNull);
      expect(find.text('Kecocokan'), findsOneWidget);
      expect(find.textContaining('Terakhir aktif'), findsOneWidget);
    });

    testWidgets('aktivitas memakai badge status validasi', (tester) async {
      final now = DateTime(2026, 10, 8, 12);
      await pumpHome(tester);
      repository.emit([
        Device(
          deviceId: kDemoDeviceId,
          name: 'Kacamata Cerdas',
          connectivity: DeviceConnectivity.online,
          lastSeen: now,
        ),
      ]);
      await pumpFrames(tester);

      // Demo 5 item pending: label status "Menunggu", bukan nomor #1..#5.
      expect(find.text('Menunggu'), findsWidgets);
      expect(find.text('#1'), findsNothing);
    });

    testWidgets('permission-denied menampilkan pesan akses, bukan error umum', (
      tester,
    ) async {
      repository.errorToEmit = const PermissionDeniedFailure();
      await pumpHome(tester);
      await pumpFrames(tester);

      expect(
        find.text('Anda tidak memiliki akses ke data ini.'),
        findsOneWidget,
      );
      expect(find.text('Coba lagi'), findsOneWidget);
    });

    testWidgets(
      'Coba lagi membuat ulang stream perangkat, bukan provider turunan',
      (tester) async {
        repository.errorToEmit = const NetworkUnavailableFailure();
        await pumpHome(tester);
        await pumpFrames(tester);
        expect(
          find.text('Layanan tidak dapat dihubungi saat ini.'),
          findsOneWidget,
        );

        // Error dihapus sebelum stream baru dibuat; emit setelah tap agar event
        // tidak hilang sebelum subscription baru terpasang.
        repository.errorToEmit = null;
        await tester.tap(find.text('Coba lagi'));
        await tester.pump();
        repository.emit([
          Device(
            deviceId: kDemoDeviceId,
            name: 'Kacamata Cerdas',
            connectivity: DeviceConnectivity.online,
            lastSeen: DateTime.now(),
            batteryPct: 82,
          ),
        ]);
        await pumpFrames(tester);

        expect(find.text('Kacamata Cerdas'), findsOneWidget);
        expect(
          find.text('Layanan tidak dapat dihubungi saat ini.'),
          findsNothing,
        );
      },
    );
  });
}
