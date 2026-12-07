import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/entities/cached_snapshot.dart';
import '../../../../core/errors/firebase_error_mapper.dart';
import '../models/detection_model.dart';
import 'detection_data_source.dart';
import '../../domain/entities/detection.dart';

/// Sumber data pembacaan berbasis Firestore.
///
/// Read-only: tidak ada tulis apa pun di sini. Query memakai
/// `orderBy createdAt DESC` + `limit` sesuai `docs/firestore_schema.md`
/// bagian 7.3 (single-field, tanpa composite index).
class FirestoreDetectionDataSource implements DetectionDataSource {
  FirestoreDetectionDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Stream<CachedSnapshot<List<Detection>>> watchLatestDetections({
    required String deviceId,
    required String deviceName,
    int limit = 10,
  }) {
    final snapshots = _firestore
        .collection(detectionsCollectionPath(deviceId))
        .orderBy(DetectionFields.createdAt, descending: true)
        .limit(limit)
        .snapshots(includeMetadataChanges: true);
    return mapFirebaseStreamErrors(snapshots).map((snapshot) {
      final detections = snapshot.docs
          .map(
            (doc) => DetectionModel.fromDocument(
              doc,
              deviceId: deviceId,
              deviceName: deviceName,
            ),
          )
          .toList(growable: false);
      return CachedSnapshot(
        detections,
        isFromCache: snapshot.metadata.isFromCache,
      );
    });
  }

  @override
  Stream<CachedSnapshot<Detection?>> watchDetection({
    required String deviceId,
    required String deviceName,
    required String detectionId,
  }) {
    // Satu dokumen saja: biaya baca 1 + perubahan, bukan seluruh halaman.
    final snapshots = _firestore
        .doc(detectionDocPath(deviceId, detectionId))
        .snapshots(includeMetadataChanges: true);
    return mapFirebaseStreamErrors(snapshots).map((doc) {
      final detection = doc.exists
          ? DetectionModel.fromDocument(
              doc,
              deviceId: deviceId,
              deviceName: deviceName,
            )
          : null;
      return CachedSnapshot(detection, isFromCache: doc.metadata.isFromCache);
    });
  }
}
