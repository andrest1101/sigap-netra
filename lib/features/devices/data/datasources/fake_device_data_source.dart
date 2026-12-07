import 'dart:async';

import '../../../../core/constants/demo_ids.dart';
import '../../../../core/entities/cached_snapshot.dart';
import 'device_data_source.dart';

import '../../domain/entities/device.dart';
import '../../domain/repositories/device_repository.dart';

/// Sumber data perangkat simulasi untuk mode pengembang.
///
/// Menghasilkan satu perangkat yang bergerak terhadap waktu nyata sehingga
/// status online/terputus benar-benar berubah tanpa perlu perangkat keras.
/// Data disimpan in-memory dan hilang saat aplikasi ditutup, sesuai sifat
/// simulasi.
class FakeDeviceDataSource implements DeviceDataSource {
  // ID perangkat demo lokal dari `demo_ids.dart`. Bukan format `deviceId`
  // Firestore final dan tidak boleh dipakai sebagai sumber kebenaran pairing.
  static const String _deviceId = kDemoDeviceId;
  static const String _deviceName = kDemoDeviceName;
  static const String _deviceModel = 'MaixCAM';

  final StreamController<CachedSnapshot<List<Device>>> _devicesController =
      StreamController<CachedSnapshot<List<Device>>>.broadcast();

  final StreamController<CachedSnapshot<Device?>> _deviceController =
      StreamController<CachedSnapshot<Device?>>.broadcast();

  Timer? _heartbeatTimer;

  DateTime _lastSeen = DateTime.now();

  /// `_lastSeen` bergerak maju tiap heartbeat sehingga ambang 90 detik
  /// benar-benar teruji selama pengembangan.
  void start({Duration interval = const Duration(seconds: 30)}) {
    if (_heartbeatTimer != null) return;
    _heartbeatTimer = Timer.periodic(interval, (_) {
      _lastSeen = DateTime.now();
      _emit();
    });
  }

  void _emit() {
    final now = DateTime.now();
    final device = _build(now);
    _devicesController.add(CachedSnapshot([device]));
    _deviceController.add(CachedSnapshot(device));
  }

  Device _build(DateTime now) {
    return Device(
      deviceId: _deviceId,
      name: _deviceName,
      model: _deviceModel,
      firmwareVersion: 'simulasi-1.0.0',
      wifiSsid: 'Jaringan-Rumah',
      lastSeen: _lastSeen,
      bootCount: 42,
      // Nilai demo untuk presentasi; BUKAN klaim hardware. Keberadaan baterai
      // tetap [PERLU KONFIRMASI] tim hardware.
      batteryPct: 82,
      members: const <String, String>{kDemoUserId: 'owner'},
      createdAt: DateTime(2026, 1, 1),
      updatedAt: _lastSeen,
      settings: const DeviceSettings(uploadThumbnails: false, uploadText: true),
      connectivity: deriveConnectivity(lastSeen: _lastSeen, now: now),
    );
  }

  @override
  Stream<CachedSnapshot<List<Device>>> watchMyDevices({required String uid}) {
    // Simulasi: perangkat demo terlihat untuk SEMUA akun yang masuk (termasuk
    // tamu) supaya UI dapat dipresentasikan/dicoba tanpa hardware. Filter
    // keanggotaan yang sebenarnya hanya ada di `FirestoreDeviceDataSource`
    // (pembacaan `members.<uid>`).
    start();
    final now = DateTime.now();
    return Stream<CachedSnapshot<List<Device>>>.multi((controller) {
      controller.add(CachedSnapshot([_build(now)]));
      final subscription = _devicesController.stream.listen(controller.add);
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Stream<CachedSnapshot<Device?>> watchDevice(String deviceId) {
    if (deviceId != _deviceId) {
      return Stream<CachedSnapshot<Device?>>.value(
        const CachedSnapshot<Device?>(null),
      );
    }
    start();
    final now = DateTime.now();
    return Stream<CachedSnapshot<Device?>>.multi((controller) {
      controller.add(CachedSnapshot(_build(now)));
      final subscription = _deviceController.stream.listen(controller.add);
      controller.onCancel = subscription.cancel;
    });
  }

  void dispose() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _devicesController.close();
    _deviceController.close();
  }
}

/// Implementasi [DeviceRepository] untuk data simulasi.
class FakeDeviceRepositoryImpl implements DeviceRepository {
  FakeDeviceRepositoryImpl(this._dataSource);

  final FakeDeviceDataSource _dataSource;

  @override
  Stream<CachedSnapshot<List<Device>>> watchMyDevices({required String uid}) =>
      _dataSource.watchMyDevices(uid: uid);

  @override
  Stream<CachedSnapshot<Device?>> watchDevice(String deviceId) =>
      _dataSource.watchDevice(deviceId);
}
