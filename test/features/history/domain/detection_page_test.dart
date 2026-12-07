import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/features/history/domain/entities/detection_page.dart';

void main() {
  group('DetectionPage', () {
    test('default halaman dianggap segar', () {
      const page = DetectionPage(items: []);

      expect(page.isFromCache, isFalse);
    });

    test('penanda cache ikut kesetaraan halaman', () {
      const fresh = DetectionPage(items: []);
      const cached = DetectionPage(items: [], isFromCache: true);

      expect(cached.isFromCache, isTrue);
      expect(cached, isNot(equals(fresh)));
    });
  });
}
