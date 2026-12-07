import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/errors/app_failure.dart';
import 'package:sigap_netra_app/core/entities/cached_snapshot.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/core/time/now_provider.dart';
import 'package:sigap_netra_app/core/widgets/battery_ring.dart';
import 'package:sigap_netra_app/core/widgets/status_chip.dart';
import 'package:sigap_netra_app/features/auth/domain/entities/app_user.dart';
import 'package:sigap_netra_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:sigap_netra_app/features/devices/domain/entities/device.dart';
import 'package:sigap_netra_app/features/devices/domain/repositories/device_repository.dart';
import 'package:sigap_netra_app/features/devices/presentation/providers/devices_providers.dart';
import 'package:sigap_netra_app/features/devices/presentation/screens/device_list_screen.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

import '../../../helpers/fake_app_graph.dart';

class _EmptyDeviceRepository implements DeviceRepository {
  const _EmptyDeviceRepository();

  @override
  Stream<CachedSnapshot<List<Device>>> watchMyDevices({required String uid}) =>
      Stream<CachedSnapshot<List<Device>>>.value(
        const CachedSnapshot(<Device>[]),
      );

  @override
  Stream<CachedSnapshot<Device?>> watchDevice(String deviceId) =>
      Stream<CachedSnapshot<Device?>>.value(
        const CachedSnapshot<Device?>(null),
      );
}

class _FailingDeviceRepository implements DeviceRepository {
  const _FailingDeviceRepository();

  @override
  Stream<CachedSnapshot<List<Device>>> watchMyDevices({required String uid}) =>
      Stream<CachedSnapshot<List<Device>>>.error(
        const NetworkUnavailableFailure(),
      );

  @override
  Stream<CachedSnapshot<Device?>> watchDevice(String deviceId) =>
      Stream<CachedSnapshot<Device?>>.error(const NetworkUnavailableFailure());
}

class _OneDeviceRepository implements DeviceRepository {
  const _OneDeviceRepository(this.device);

  final Device device;

  @override
  Stream<CachedSnapshot<List<Device>>> watchMyDevices({required String uid}) =>
      Stream.value(CachedSnapshot(<Device>[device]));

  @override
  Stream<CachedSnapshot<Device?>> watchDevice(String deviceId) =>
      Stream.value(CachedSnapshot<Device?>(device));
}

void main() {
  Future<void> pumpDevices(
    WidgetTester tester,
    DeviceRepository repository, {
    double textScale = 1.0,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final graph = FakeAppGraph();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          nowProvider.overrideWithValue(DateTime.now),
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
          home: const DeviceListScreen(),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('Perangkat 360x640 @1,3x: empty state tanpa overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpDevices(tester, const _EmptyDeviceRepository(), textScale: 1.3);

    expect(tester.takeException(), isNull);
    expect(find.text('Belum ada perangkat'), findsOneWidget);
    expect(
      find.text('Tambahkan perangkat untuk mulai memantau.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Perangkat 360x640 @1,3x: error state + Coba lagi dapat dicapai',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpDevices(
        tester,
        const _FailingDeviceRepository(),
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Terjadi kesalahan'), findsOneWidget);
      final retry = find.text('Coba lagi');
      expect(retry, findsOneWidget);
      await tester.ensureVisible(retry);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getRect(retry).bottom, lessThanOrEqualTo(640));
    },
  );

  Device makeDevice(DeviceConnectivity connectivity) => Device(
    deviceId: 'device-1',
    name: 'Kacamata Cerdas',
    connectivity: connectivity,
    lastSeen: connectivity == DeviceConnectivity.online
        ? DateTime.now()
        : DateTime.now().subtract(const Duration(minutes: 3)),
    model: 'MaixCAM',
    firmwareVersion: 'simulasi-1.0.0',
    batteryPct: 82,
  );

  testWidgets('Perangkat 360x640 @1,3x: kartu status + empat aksi cepat utuh', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpDevices(
      tester,
      _OneDeviceRepository(makeDevice(DeviceConnectivity.online)),
      textScale: 1.3,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Kacamata Cerdas'), findsOneWidget);
    expect(find.byType(StatusDot), findsOneWidget);
    expect(find.byType(BatteryRing), findsOneWidget);
    for (final label in [
      'Sinkronkan',
      'QR Wi-Fi',
      'Ucapkan teks',
      'Mulai ulang',
    ]) {
      expect(find.text(label), findsOneWidget, reason: '$label tidak tampil');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline: status Terputus + satu catatan perintah diantre', (
    tester,
  ) async {
    await pumpDevices(
      tester,
      _OneDeviceRepository(makeDevice(DeviceConnectivity.offline)),
    );

    expect(find.byType(StatusDot), findsOneWidget);
    expect(
      find.text(
        'Alat sedang tidak tersambung — perintah dijalankan otomatis begitu alat kembali.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
