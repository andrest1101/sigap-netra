import '../../../../core/entities/cached_snapshot.dart';
import '../../domain/entities/device.dart';
import '../../domain/repositories/device_repository.dart';

/// Memantau daftar perangkat milik pengguna untuk Beranda dan Perangkat.
class WatchMyDevices {
  const WatchMyDevices(this._repository);

  final DeviceRepository _repository;

  Stream<CachedSnapshot<List<Device>>> call({required String uid}) =>
      _repository.watchMyDevices(uid: uid);
}

/// Memantau satu perangkat untuk layar detail.
class WatchDevice {
  const WatchDevice(this._repository);

  final DeviceRepository _repository;

  Stream<CachedSnapshot<Device?>> call(String deviceId) =>
      _repository.watchDevice(deviceId);
}
