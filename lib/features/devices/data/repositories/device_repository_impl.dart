import '../../../../core/entities/cached_snapshot.dart';
import '../../domain/entities/device.dart';
import '../../domain/repositories/device_repository.dart';
import '../datasources/device_data_source.dart';

/// Implementasi [DeviceRepository] di atas kontrak [DeviceDataSource].
class DeviceRepositoryImpl implements DeviceRepository {
  DeviceRepositoryImpl(this._dataSource);

  final DeviceDataSource _dataSource;

  @override
  Stream<CachedSnapshot<List<Device>>> watchMyDevices({required String uid}) =>
      _dataSource.watchMyDevices(uid: uid);

  @override
  Stream<CachedSnapshot<Device?>> watchDevice(String deviceId) =>
      _dataSource.watchDevice(deviceId);
}
