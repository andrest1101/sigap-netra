import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/utils/day_groups.dart';

void main() {
  group('groupByDay', () {
    test('daftar kosong menghasilkan tanpa grup', () {
      expect(groupByDay<int>([], (value) => DateTime(2026)), isEmpty);
    });

    test('item pada hari yang sama digabung dan mempertahankan urutan', () {
      final items = [
        DateTime(2026, 12, 7, 18, 30),
        DateTime(2026, 12, 7, 9, 5),
        DateTime(2026, 12, 7),
      ];

      final groups = groupByDay<DateTime>(items, (value) => value);

      expect(groups, hasLength(1));
      expect(groups.single.day, DateTime(2026, 12, 7));
      expect(groups.single.items, items);
    });

    test('hari berbeda menjadi grup terpisah sesuai kemunculan', () {
      final items = [
        DateTime(2026, 12, 7, 10),
        DateTime(2026, 12, 6, 22),
        DateTime(2026, 12, 7, 1),
      ];

      final groups = groupByDay<DateTime>(items, (value) => value);

      expect(groups.map((group) => group.day), [
        DateTime(2026, 12, 7),
        DateTime(2026, 12, 6),
        DateTime(2026, 12, 7),
      ]);
      expect(groups.first.items, hasLength(1));
      expect(groups[1].items, hasLength(1));
      // Grup tidak digabung ulang: urutan masukan adalah kontraknya.
      expect(groups.last.items, hasLength(1));
    });

    test('memakai dateOf, bukan tanggal item itu sendiri', () {
      final items = ['a', 'b'];

      final groups = groupByDay<String>(
        items,
        (value) =>
            value == 'a' ? DateTime(2026, 12, 6, 8) : DateTime(2026, 12, 6, 20),
      );

      expect(groups, hasLength(1));
      expect(groups.single.items, ['a', 'b']);
    });
  });
}
