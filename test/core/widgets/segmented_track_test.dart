import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/core/widgets/segmented_track.dart';

/// Regresi: sebelum widget bersama ini, `InkWell` mengikuti tinggi ikon/label
/// (~18 dp) di tengah thumb 40 dp. Ketuk di bagian atas/bawah segmen tidak
/// bereaksi sehingga pengguna merasa hanya tulisan di tengah yang bisa diketuk.
enum _Tab { first, second, third }

const _options = [
  SegmentedTrackOption<_Tab>(
    value: _Tab.first,
    label: 'Gabungan',
    icon: Icons.grid_view_rounded,
  ),
  SegmentedTrackOption<_Tab>(
    value: _Tab.second,
    label: 'Uang',
    icon: Icons.payments_rounded,
  ),
  SegmentedTrackOption<_Tab>(
    value: _Tab.third,
    label: 'Menu-Teks',
    icon: Icons.text_snippet_rounded,
  ),
];

void main() {
  Future<void> pumpTrack(
    WidgetTester tester, {
    required _Tab selected,
    required ValueChanged<_Tab> onChanged,
    double textScale = 1.0,
    int count = 3,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SegmentedTrack<_Tab>(
                options: _options.sublist(0, count),
                selected: selected,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('empat sudut setiap segmen tidak aktif dapat diketuk', (
    tester,
  ) async {
    final changes = <_Tab>[];
    await pumpTrack(tester, selected: _Tab.first, onChanged: changes.add);

    final rect = tester.getRect(find.byType(SegmentedTrack<_Tab>));
    final segmentWidth = rect.width / 3;
    // 4 dp padding track + 5 dp jauh dari sudut membulat.
    const inset = 4.0 + 5.0;
    final xs = [
      rect.left + inset,
      rect.left + segmentWidth - inset,
      rect.left + segmentWidth + inset,
      rect.left + 2 * segmentWidth - inset,
      rect.left + 2 * segmentWidth + inset,
      rect.right - inset,
    ];
    final ys = [rect.top + 5, rect.bottom - 5];

    // Empat sudut segmen "Uang" (indeks 1).
    for (final x in [xs[2], xs[3]]) {
      for (final y in ys) {
        await tester.tapAt(Offset(x, y));
      }
    }
    // Empat sudut segmen "Menu-Teks" (indeks 2).
    for (final x in [xs[4], xs[5]]) {
      for (final y in ys) {
        await tester.tapAt(Offset(x, y));
      }
    }

    expect(changes, [
      _Tab.second,
      _Tab.second,
      _Tab.second,
      _Tab.second,
      _Tab.third,
      _Tab.third,
      _Tab.third,
      _Tab.third,
    ]);
  });

  testWidgets('segmen aktif tidak memicu onChanged lagi', (tester) async {
    final changes = <_Tab>[];
    await pumpTrack(tester, selected: _Tab.first, onChanged: changes.add);
    await tester.tap(find.text('Gabungan'));
    await tester.pump();
    expect(changes, isEmpty);
  });

  testWidgets('label di tengah tetap dapat diketuk', (tester) async {
    final changes = <_Tab>[];
    await pumpTrack(tester, selected: _Tab.first, onChanged: changes.add);
    await tester.tap(find.text('Uang'));
    expect(changes, [_Tab.second]);
  });

  testWidgets('semantics menandai tombol dan status terpilihnya', (
    tester,
  ) async {
    await pumpTrack(tester, selected: _Tab.second, onChanged: (_) {});

    // Semantics dari FittedBox/Text tidak punya `button`; hanya segmen yang
    // kita tandai sendiri yang ikut terpilih di sini.
    final semantics = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .where((node) => node.properties.button == true)
        .toList();
    expect(semantics, hasLength(3));
    expect(semantics[0].properties.selected, isFalse);
    expect(semantics[1].properties.selected, isTrue);
    expect(semantics[2].properties.selected, isFalse);
  });

  testWidgets('dua segmen: lebar sama dan pilihan berpindah setelah ketuk', (
    tester,
  ) async {
    _Tab selected = _Tab.first;
    await pumpTrack(
      tester,
      selected: selected,
      onChanged: (value) => selected = value,
      count: 2,
    );

    final rect = tester.getRect(find.byType(SegmentedTrack<_Tab>));
    final inkwells = find.byType(InkWell);
    expect(inkwells, findsNWidgets(2));
    final first = tester.getRect(inkwells.at(0));
    final second = tester.getRect(inkwells.at(1));
    // Yang sama lebar adalah area sentuh segmennya, bukan lebar teks label.
    expect(first.width, closeTo(second.width, 1));
    expect(first.height, 40);
    expect(second.height, 40);
    expect(rect.height, 48);

    // Tepi atas segmen kedua — bukan labelnya.
    await tester.tapAt(Offset(rect.right - 20, rect.top + 5));
    expect(selected, _Tab.second);
  });

  testWidgets('360x640 @1,3x: label utuh, tanpa overflow, tetap bisa diketuk', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final changes = <_Tab>[];
    await pumpTrack(
      tester,
      selected: _Tab.first,
      onChanged: changes.add,
      textScale: 1.3,
    );

    expect(tester.takeException(), isNull);
    final label = tester.getRect(find.text('Menu-Teks'));
    final track = tester.getRect(find.byType(SegmentedTrack<_Tab>));
    expect(label.right, lessThanOrEqualTo(track.right));
    await tester.tapAt(Offset(track.right - 20, track.bottom - 5));
    expect(changes, [_Tab.third]);
    expect(tester.takeException(), isNull);
  });
}
