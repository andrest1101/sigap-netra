import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/core/theme/design_tokens.dart';
import 'package:sigap_netra_app/core/widgets/back_app_bar.dart';
import 'package:sigap_netra_app/core/widgets/content_width.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child, {Size? size}) async {
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: child));
  }

  group('ContentWidth', () {
    testWidgets('melebar penuh di ponsel 390 dp', (tester) async {
      await pump(
        tester,
        const Scaffold(body: ContentWidth(child: SizedBox.expand())),
        size: const Size(390, 844),
      );

      final rect = tester.getRect(find.byType(ContentWidth));
      expect(rect.width, 390);
      expect(rect.left, 0);
    });

    testWidgets('dibatasi 640 dp dan dipusatkan di tablet 1000 dp', (
      tester,
    ) async {
      await pump(
        tester,
        const Scaffold(
          body: ContentWidth(
            child: SizedBox.expand(key: ValueKey('content-width-child')),
          ),
        ),
        size: const Size(1000, 900),
      );

      final rect = tester.getRect(
        find.byKey(const ValueKey('content-width-child')),
      );
      expect(rect.width, DesignTokens.maxContentWidth);
      expect(rect.left, (1000 - DesignTokens.maxContentWidth) / 2);
    });

    testWidgets('meneruskan tinggi terbatas ke ListView di dalamnya', (
      tester,
    ) async {
      await pump(
        tester,
        Scaffold(
          body: ContentWidth(
            child: ListView(
              children: const [SizedBox(height: 120), SizedBox(height: 120)],
            ),
          ),
        ),
        size: const Size(800, 600),
      );

      expect(tester.takeException(), isNull);
      final list = tester.getRect(find.byType(ListView));
      expect(list.width, DesignTokens.maxContentWidth);
      expect(list.height, 600);
    });
  });

  group('BackAppBar', () {
    testWidgets('memakai permukaan putih + hairline agar terpisah dari body', (
      tester,
    ) async {
      await pump(
        tester,
        Scaffold(
          appBar: BackAppBar(
            title: const Text('Layar anak'),
            fallbackRoute: '/',
          ),
          body: const SizedBox.shrink(),
        ),
      );

      final theme = Theme.of(tester.element(find.byType(BackAppBar)));
      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.backgroundColor, theme.colorScheme.surfaceContainerLowest);
      expect(appBar.elevation, 0);
      expect(appBar.scrolledUnderElevation, 0);
      expect(appBar.shape, isA<Border>());
      final border = appBar.shape! as Border;
      expect(border.bottom.width, 1);
      expect(border.bottom.color, theme.colorScheme.outlineVariant);
    });

    testWidgets('selalu menyediakan tombol kembali eksplisit', (tester) async {
      await pump(
        tester,
        Scaffold(
          appBar: BackAppBar(
            title: const Text('Layar anak'),
            fallbackRoute: '/',
          ),
          body: const SizedBox.shrink(),
        ),
      );

      expect(find.byType(BackButton), findsOneWidget);
    });
  });
}
