import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/core/theme/design_tokens.dart';
import 'package:sigap_netra_app/core/widgets/gradient_header.dart';
import 'package:sigap_netra_app/core/widgets/large_title_scaffold.dart';

double _luminance(Color color) {
  double channel(double value) => value <= 0.04045
      ? value / 12.92
      : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double _contrast(Color a, Color b) {
  final first = _luminance(a);
  final second = _luminance(b);
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

void main() {
  Future<void> pumpHeader(
    WidgetTester tester, {
    String? subtitle = '25+ pembacaan dimuat',
    TextScaler textScaler = const TextScaler.linear(1.0),
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: textScaler),
            child: LargeTitleScaffold(
              title: 'Riwayat',
              subtitle: subtitle,
              actions: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.more_vert_rounded),
                ),
              ],
              body: const SizedBox(height: 2000),
            ),
          ),
        ),
      ),
    );
  }

  group('LargeTitleScaffold', () {
    testWidgets('judul dan aksi sebaris di app bar atas, bukan header turun', (
      tester,
    ) async {
      await pumpHeader(tester);

      expect(tester.takeException(), isNull);
      final title = tester.widget<Text>(find.text('Riwayat'));
      expect(title.style?.fontSize, 18);
      expect(title.style?.fontWeight, FontWeight.w600);
      expect(find.text('25+ pembacaan dimuat'), findsOneWidget);

      // Judul harus berada di toolbar atas (56 dp), bukan di bawah baris aksi.
      final titleTop = tester.getTopLeft(find.text('Riwayat')).dy;
      expect(titleTop, lessThan(80));

      // Ikon aksi dan judul berbagi baris yang sama.
      final titleCenter = tester.getCenter(find.text('Riwayat')).dy;
      final actionCenter = tester
          .getCenter(find.byIcon(Icons.more_vert_rounded))
          .dy;
      expect((titleCenter - actionCenter).abs(), lessThan(12));

      // Subjudul berada di bawah judul, bukan di atasnya.
      final subtitleTop = tester
          .getTopLeft(find.text('25+ pembacaan dimuat'))
          .dy;
      expect(subtitleTop, greaterThan(titleCenter));
    });

    testWidgets('header tetap menempel di atas saat konten digulir', (
      tester,
    ) async {
      await pumpHeader(tester);
      final before = tester.getTopLeft(find.text('Riwayat')).dy;

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -320),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final after = tester.getTopLeft(find.text('Riwayat')).dy;
      expect((after - before).abs(), lessThan(1));
      expect(find.text('Riwayat'), findsOneWidget);
    });

    testWidgets('tanpa subjudul tetap lapang dan tidak overflow', (
      tester,
    ) async {
      await pumpHeader(tester, subtitle: null);
      expect(tester.takeException(), isNull);
      expect(find.text('Riwayat'), findsOneWidget);
    });

    testWidgets('360x800 teks 1,3x tidak memotong judul atau aksi', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpHeader(tester, textScaler: const TextScaler.linear(1.3));

      expect(tester.takeException(), isNull);
      expect(find.text('Riwayat'), findsOneWidget);
      expect(find.byIcon(Icons.more_vert_rounded), findsOneWidget);
    });

    testWidgets('notice tampil di bawah header dan tidak ikut menggulir', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: LargeTitleScaffold(
            title: 'Riwayat',
            notice: const Text('Mode luring'),
            body: const SizedBox(height: 2000),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final headerBottom = tester.getBottomLeft(find.byType(GradientHeader)).dy;
      final noticeTop = tester.getTopLeft(find.text('Mode luring')).dy;
      expect(noticeTop, greaterThanOrEqualTo(headerBottom));

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -320),
      );
      await tester.pumpAndSettle();

      // Banner adalah chrome tetap: menggulir konten tidak memindahkannya.
      expect(tester.getTopLeft(find.text('Mode luring')).dy, noticeTop);
    });
  });

  group('LargeTitleScaffold header gradient', () {
    Future<void> pumpGradient(
      WidgetTester tester, {
      String? subtitle = 'Lihat semua hasil pembacaan',
      double? progress,
      Size size = const Size(390, 844),
      TextScaler textScaler = const TextScaler.linear(1.0),
    }) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: textScaler),
              child: LargeTitleScaffold(
                title: 'Riwayat',
                subtitle: subtitle,
                headerProgress: progress,
                actions: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.more_vert_rounded),
                  ),
                ],
                body: const SizedBox(height: 800),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('aksi header putih di atas violet dan tetap target 48 dp', (
      tester,
    ) async {
      await pumpGradient(tester);

      // Warna yang benar-benar dipakai ikon, bukan warna tema global
      // (`onSurfaceVariant` hanya ≈1,2:1 di atas violet header).
      final iconContext = tester.element(find.byIcon(Icons.more_vert_rounded));
      expect(IconTheme.of(iconContext).color, Colors.white);

      // HeaderActionBar memakai IconButtonTheme lokal yang menggantikan tema
      // global, jadi target sentuh 48 dp harus tetap ada.
      final size = tester.getSize(find.byType(IconButton));
      expect(size.width, greaterThanOrEqualTo(DesignTokens.minTouchTarget));
      expect(size.height, greaterThanOrEqualTo(DesignTokens.minTouchTarget));

      expect(
        _contrast(Colors.white, BrandColors.headerViolet),
        greaterThanOrEqualTo(4.5),
      );
    });

    testWidgets('judul tetap sebaris dengan aksi di dalam header gradient', (
      tester,
    ) async {
      await pumpGradient(tester);

      expect(tester.takeException(), isNull);
      final titleCenter = tester.getCenter(find.text('Riwayat')).dy;
      final actionCenter = tester
          .getCenter(find.byIcon(Icons.more_vert_rounded))
          .dy;
      expect((titleCenter - actionCenter).abs(), lessThan(12));
    });

    testWidgets('garis progres tidak mengubah tinggi header', (tester) async {
      await pumpGradient(tester, progress: null);
      final withoutProgress = tester
          .getSize(find.byType(GradientHeader))
          .height;

      await pumpGradient(tester, progress: 0.4);
      final withProgress = tester.getSize(find.byType(GradientHeader)).height;

      expect(tester.takeException(), isNull);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      // Garis progres adalah lapisan `Positioned` (chrome), bukan anak layout,
      // jadi kemunculannya tidak boleh menggeser konten di bawah header.
      expect(withProgress, withoutProgress);
    });

    testWidgets('isi header sejajar kolom konten 640 di tablet', (
      tester,
    ) async {
      await pumpGradient(tester, size: const Size(800, 1280));

      expect(tester.takeException(), isNull);
      // Padding halaman 20 dp di dalam kolom 640 yang dipusatkan.
      final expectedLeft =
          (800 - DesignTokens.maxContentWidth) / 2 + DesignTokens.spacePage;
      expect(
        tester.getTopLeft(find.text('Riwayat')).dx,
        closeTo(expectedLeft, 0.5),
      );
    });
  });
}
