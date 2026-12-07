import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigap_netra_app/core/entities/cached_snapshot.dart';
import 'package:sigap_netra_app/features/devices/domain/entities/device.dart';
import 'package:sigap_netra_app/features/devices/domain/repositories/device_repository.dart';
import 'package:sigap_netra_app/features/devices/presentation/providers/devices_providers.dart';
import 'package:sigap_netra_app/features/provisioning/presentation/screens/wifi_provisioning_screen.dart';
import 'package:sigap_netra_app/features/settings/presentation/providers/settings_providers.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

/// Repository perangkat tiruan dengan `lastSeen` yang hanya bergerak saat test
/// memintanya — meniru heartbeat device baru setelah QR dipindai.
class _FakeDeviceRepository implements DeviceRepository {
  static const String deviceId = 'simulasi-maixcam-1';

  /// `lastSeen` patokan (data terakhir sebelum QR dipindai).
  static final DateTime baseline = DateTime(2026, 10, 18, 12);

  final StreamController<Device?> _controller =
      StreamController<Device?>.broadcast();

  Device device({DateTime? lastSeen}) => Device(
    deviceId: deviceId,
    name: 'Kacamata Cerdas',
    model: 'MaixCAM',
    connectivity: DeviceConnectivity.online,
    lastSeen: lastSeen ?? baseline,
  );

  @override
  Stream<CachedSnapshot<List<Device>>> watchMyDevices({required String uid}) =>
      _controller.stream.map(
        (device) => CachedSnapshot(device == null ? <Device>[] : [device]),
      );

  @override
  Stream<CachedSnapshot<Device?>> watchDevice(String id) => _controller.stream
      .map((device) => CachedSnapshot(device?.deviceId == id ? device : null));

  void emit(Device value) => _controller.add(value);

  Future<void> close() => _controller.close();
}

void main() {
  late _FakeDeviceRepository repository;
  late SharedPreferences preferences;

  setUp(() async {
    repository = _FakeDeviceRepository();
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });
  tearDown(() => repository.close());

  Future<void> pumpScreen(WidgetTester tester, {double textScale = 1.0}) async {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceRepositoryProvider.overrideWithValue(repository),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const MaterialApp(
          locale: Locale('id'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: WifiProvisioningScreen(
            deviceId: _FakeDeviceRepository.deviceId,
          ),
        ),
      ),
    );
  }

  /// Isi form lalu jalan sampai langkah "Menunggu alat" (indeks 2).
  Future<void> goToWaitingStep(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).first, 'Hotspot-Andre');
    await tester.enterText(find.byType(TextFormField).last, 'rahasia123');

    // Stepper menyimpan konten semua langkah di tree (crossfade), jadi
    // "Lanjut" milik langkah Jaringan adalah yang pertama.
    final next = find.text('Lanjut').first;
    await tester.ensureVisible(next);
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();

    // "Lanjut" kedua = tombol panel QR menuju langkah menunggu.
    final startWaiting = find.text('Lanjut').last;
    await tester.ensureVisible(startWaiting);
    await tester.pump();
    await tester.tap(startWaiting);
    await tester.pump();
  }

  testWidgets('langkah QR merender QrImageView dari kredensial form', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextFormField).first, 'Hotspot-Andre');
    await tester.enterText(find.byType(TextFormField).last, 'rahasia123');

    final next = find.text('Lanjut').first;
    await tester.ensureVisible(next);
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // Kode benar-benar dirender (QrImageView.data privat di qr_flutter 4.x;
    // isi payload diuji di build_wifi_qr_payload_test).
    final qr = tester.widget<QrImageView>(find.byType(QrImageView));
    expect(qr.size, 220);
    expect(find.textContaining('format Wi-Fi standar'), findsOneWidget);
    // Kata sandi tidak pernah ditampilkan di panel QR.
    expect(find.text('rahasia123'), findsNothing);

    // Pembungkus Semantics untuk pembaca layar ikut terpasang pada kode QR.
    final wrappers = tester.widgetList<Semantics>(find.byType(Semantics));
    expect(
      wrappers.any(
        (s) =>
            s.properties.image == true && s.properties.label == 'Tampilkan QR',
      ),
      isTrue,
    );
  });

  testWidgets('header 3 langkah kustom hanya membangun isi langkah aktif', (
    tester,
  ) async {
    await pumpScreen(tester);

    // Header selalu menyebut ketiga langkah, tanpa Stepper Material.
    expect(find.text('Jaringan'), findsOneWidget);
    expect(find.text('Tampilkan QR'), findsOneWidget);
    expect(find.text('Menunggu alat'), findsOneWidget);
    expect(find.byType(Stepper), findsNothing);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.byType(QrImageView), findsNothing);

    await tester.enterText(find.byType(TextFormField).first, 'Hotspot-Andre');
    await tester.enterText(find.byType(TextFormField).last, 'rahasia123');
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    // Isi Jaringan dilepas; hanya panel QR aktif yang hidup di tree.
    expect(find.byType(TextFormField), findsNothing);
    expect(find.byType(QrImageView), findsOneWidget);

    // Langkah selesai bisa diketuk untuk kembali.
    await tester.tap(find.text('Jaringan'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.byType(QrImageView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('360x640 @1,3x: tiga langkah dapat diselesaikan tanpa overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpScreen(tester, textScale: 1.3);

    expect(tester.takeException(), isNull);
    expect(find.text('Jaringan'), findsOneWidget);
    expect(find.text('Tampilkan QR'), findsOneWidget);
    expect(find.text('Menunggu alat'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Hotspot-Andre');
    await tester.enterText(find.byType(TextFormField).last, 'rahasia123');
    final nextFromNetwork = find.text('Lanjut');
    await tester.ensureVisible(nextFromNetwork);
    await tester.pump();
    await tester.tap(nextFromNetwork);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(QrImageView), findsOneWidget);
    final nextFromQr = find.text('Lanjut');
    await tester.ensureVisible(nextFromQr);
    await tester.pump();
    await tester.tap(nextFromQr);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('120'), findsOneWidget);
    expect(find.textContaining('Menunggu 120 dtk'), findsOneWidget);
  });

  testWidgets('mode Wi-Fi rumah mengubah panduan isian', (tester) async {
    await pumpScreen(tester);

    expect(
      find.text(
        'Nyalakan hotspot ponsel, lalu masukkan nama dan kata sandi hotspotnya.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Wi-Fi rumah'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Masukkan nama dan kata sandi Wi-Fi rumah yang akan dipakai kacamata.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ingat nama jaringan menyimpan SSID dan mem-prefill', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextFormField).first, 'Hotspot-Andre');
    await tester.enterText(find.byType(TextFormField).last, 'rahasia123');
    await tester.tap(find.byType(Switch));
    await tester.pump();

    final next = find.text('Lanjut');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();

    // Hanya SSID yang disimpan; kata sandi tidak pernah ditulis.
    expect(
      preferences.getString('provisioning.remembered_ssid.hotspot'),
      'Hotspot-Andre',
    );
    expect(
      preferences.getKeys().any(
        (key) => key.toLowerCase().contains('password'),
      ),
      isFalse,
    );

    // Buka ulang layar: SSID terisi otomatis dan switch aktif kembali.
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpScreen(tester);

    expect(find.text('Hotspot-Andre'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('detak baru setelah QR dipindai menampilkan "terhubung"', (
    tester,
  ) async {
    await pumpScreen(tester);
    // Data perangkat terakhir sebelum pemindaian.
    repository.emit(repository.device());
    await tester.pump();

    await goToWaitingStep(tester);
    expect(find.text('120'), findsOneWidget);
    expect(find.textContaining('Menunggu 120 dtk'), findsOneWidget);

    // Belum ada detak baru: tetap menunggu (bukan klaim sukses kosong).
    repository.emit(repository.device());
    await tester.pump();
    expect(find.text('Perangkat berhasil terhubung.'), findsNothing);

    // Detak baru: `lastSeen` maju melewati patokan → terhubung.
    repository.emit(
      repository.device(
        lastSeen: _FakeDeviceRepository.baseline.add(
          const Duration(seconds: 30),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Perangkat berhasil terhubung.'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
    expect(find.text('Belum tersambung'), findsNothing);

    // Hitung mundur tidak lagi berjalan: lewati jauh dari 120 dtk dan state
    // sukses wajib bertahan (timer sudah dibatalkan saat terhubung).
    await tester.pump(const Duration(seconds: 130));
    expect(find.text('Perangkat berhasil terhubung.'), findsOneWidget);
    expect(find.text('Belum tersambung'), findsNothing);
  });

  testWidgets(
    'hitung mundur habis tanpa detak → "Belum tersambung" + coba lagi',
    (tester) async {
      await pumpScreen(tester);
      repository.emit(repository.device());
      await tester.pump();

      await goToWaitingStep(tester);
      expect(find.text('120'), findsOneWidget);

      // Lewati 2 menit penuh tanpa detak baru.
      await tester.pump(const Duration(seconds: 121));

      expect(find.text('Belum tersambung'), findsOneWidget);
      expect(find.textContaining('belum mengirim detak'), findsOneWidget);
      expect(find.text('Perangkat berhasil terhubung.'), findsNothing);

      // "Coba lagi" mengulang hitung mundur dari awal.
      await tester.tap(find.text('Coba lagi'));
      await tester.pump();
      expect(find.text('Belum tersambung'), findsNothing);
      expect(find.text('120'), findsOneWidget);
    },
  );
}
