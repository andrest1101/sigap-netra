import '../../../../core/entities/cached_snapshot.dart';
import '../../domain/entities/device.dart';

/// Kontrak pembacaan data perangkat.
abstract interface class DeviceRepository {
  /// Memantau perangkat milik pengguna secara berkelanjutan.
  ///
  /// [uid] adalah UID pengguna: hanya perangkat dengan `members` mencakup
  /// UID tersebut yang dikembalikan.
  Stream<CachedSnapshot<List<Device>>> watchMyDevices({required String uid});

  /// Memantau satu perangkat secara berkelanjutan.
  Stream<CachedSnapshot<Device?>> watchDevice(String deviceId);
}
