import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/entities/cached_snapshot.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/core/time/now_provider.dart';
import 'package:sigap_netra_app/features/auth/domain/entities/app_user.dart';
import 'package:sigap_netra_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:sigap_netra_app/features/devices/domain/entities/device.dart';
import 'package:sigap_netra_app/features/devices/domain/repositories/device_repository.dart';
import 'package:sigap_netra_app/features/devices/presentation/providers/devices_providers.dart';
import 'package:sigap_netra_app/features/devices/presentation/screens/device_list_screen.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

import '../../../helpers/fake_app_graph.dart';

/// Repository tiruan yang menandai snapshot sebagai cache lokal atau bukan.
///
/// Inilah satu-satunya masukan yang menentukan banner: lapisan presentasi
/// tidak menebak dari konektivitas perangkat, melainkan membaca metadata
/// Firestore yang diteruskan `CachedSnapshot.isFromCache`.
class _CachedAwareDeviceRepository implements DeviceRepository {
  const _CachedAwareDeviceRepository({required this.isFromCache});

  static const String deviceId = 'dev-banner';

  final bool isFromCache;

  Device _device() => Device(
    deviceId: deviceId,
    name: 'Kacamata Cerdas',
    model: 'MaixCAM',
    connectivity: DeviceConnectivity.online,
    lastSeen: DateTime.now(),
  );

  @override
  Stream<CachedSnapshot<List<Device>>> watchMyDevices({
    required String uid,
  }) async* {
    yield CachedSnapshot(<Device>[_device()], isFromCache: isFromCache);
  }

  @override
  Stream<CachedSnapshot<Device?>> watchDevice(String deviceId) async* {
    yield CachedSnapshot(
      deviceId == _CachedAwareDeviceRepository.deviceId ? _device() : null,
      isFromCache: isFromCache,
    );
  }
}

void main() {
  Future<void> pumpDevices(
    WidgetTester tester,
    DeviceRepository repository,
  ) async {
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

  testWidgets('snapshot cache menampilkan banner mode luring', (tester) async {
    await pumpDevices(
      tester,
      const _CachedAwareDeviceRepository(isFromCache: true),
    );

    expect(find.text('Mode luring'), findsOneWidget);
    expect(find.text('Menampilkan data dari cache perangkat.'), findsOneWidget);
  });

  testWidgets('snapshot segar tidak menampilkan banner', (tester) async {
    await pumpDevices(
      tester,
      const _CachedAwareDeviceRepository(isFromCache: false),
    );

    expect(find.text('Mode luring'), findsNothing);
  });
}
