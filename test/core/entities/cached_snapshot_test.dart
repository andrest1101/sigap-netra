import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/entities/cached_snapshot.dart';

void main() {
  group('CachedSnapshot', () {
    test('default bukan dari cache', () {
      const snapshot = CachedSnapshot<int>(42);

      expect(snapshot.data, 42);
      expect(snapshot.isFromCache, isFalse);
    });

    test('map mempertahankan penanda cache', () {
      const snapshot = CachedSnapshot<List<int>>([1, 2], isFromCache: true);

      final mapped = snapshot.map((items) => items.length);

      expect(mapped.data, 2);
      expect(mapped.isFromCache, isTrue);
    });

    test('map pada snapshot segar tetap segar', () {
      const snapshot = CachedSnapshot<int>(1);

      expect(snapshot.map((value) => value + 1).isFromCache, isFalse);
    });
  });
}
