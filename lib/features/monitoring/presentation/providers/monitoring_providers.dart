import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/entities/cached_snapshot.dart';
import '../../../../core/utils/retry_policy.dart';
import '../../domain/entities/detection.dart';
import '../../domain/repositories/detection_repository.dart';
import '../../domain/usecases/watch_detections.dart';

/// Sumber data pembacaan aktif.
///
/// Di-override di `main.dart`: `DetectionRepositoryImpl` untuk Firebase, atau
/// `FakeDetectionRepositoryImpl` saat mode pengembang aktif.
final detectionRepositoryProvider = Provider<DetectionRepository>(
  (ref) => throw UnimplementedError(
    'detectionRepositoryProvider harus di-override di main.dart atau test.',
  ),
);

final watchLatestDetectionsProvider = Provider<WatchLatestDetections>(
  (ref) => WatchLatestDetections(ref.watch(detectionRepositoryProvider)),
);

/// Pembacaan terbaru satu perangkat (Beranda + Validasi + Riwayat).
///
/// Family memakai record Dart `(deviceId, limit)`; record punya kesetaraan
/// struktural sehingga kunci family stabil antar rebuild.
final rawLatestDetectionsProvider = StreamProvider.autoDispose
    .family<CachedSnapshot<List<Detection>>, ({String deviceId, int limit})>(
      (ref, query) => ref
          .watch(watchLatestDetectionsProvider)
          .call(deviceId: query.deviceId, limit: query.limit),
      retry: noRetry,
    );

/// Pembacaan terbaru tanpa pembungkus cache — tipe publik lama dipertahankan
/// agar layar tidak perlu tahu soal metadata Firestore.
final latestDetectionsProvider = Provider.autoDispose
    .family<AsyncValue<List<Detection>>, ({String deviceId, int limit})>(
      (ref, query) => ref
          .watch(rawLatestDetectionsProvider(query))
          .whenData((snapshot) => snapshot.data),
    );

/// True bila pembacaan terbaru yang tampil berasal dari cache lokal.
final latestDetectionsFromCacheProvider = Provider.autoDispose
    .family<bool, ({String deviceId, int limit})>(
      (ref, query) =>
          ref.watch(rawLatestDetectionsProvider(query)).value?.isFromCache ??
          false,
    );

/// Satu pembacaan realtime untuk layar detail: satu dokumen, bukan halaman.
final rawDetectionProvider = StreamProvider.autoDispose
    .family<
      CachedSnapshot<Detection?>,
      ({String deviceId, String detectionId})
    >(
      (ref, query) => ref
          .watch(detectionRepositoryProvider)
          .watchDetection(
            deviceId: query.deviceId,
            detectionId: query.detectionId,
          ),
      retry: noRetry,
    );

final detectionProvider = Provider.autoDispose
    .family<AsyncValue<Detection?>, ({String deviceId, String detectionId})>(
      (ref, query) => ref
          .watch(rawDetectionProvider(query))
          .whenData((snapshot) => snapshot.data),
    );

/// True bila detail pembacaan yang tampil berasal dari cache lokal.
final detectionFromCacheProvider = Provider.autoDispose
    .family<bool, ({String deviceId, String detectionId})>(
      (ref, query) =>
          ref.watch(rawDetectionProvider(query)).value?.isFromCache ?? false,
    );
