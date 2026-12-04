import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/core/widgets/motion_switcher.dart';

void main() {
  testWidgets('state changes cross-fade through the switcher', (tester) async {
    var state = 'loading';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                MotionSwitcher(
                  child: KeyedSubtree(
                    key: ValueKey(state),
                    child: SizedBox(
                      height: 120,
                      child: Center(child: Text(state)),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => state = 'data'),
                  child: const Text('Next'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Selama transisi, state lama dan baru sama-sama ada.
    expect(find.text('loading'), findsOneWidget);
    expect(find.text('data'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('loading'), findsNothing);
    expect(find.text('data'), findsOneWidget);
  });

  testWidgets('same key updates content without replaying the transition', (
    tester,
  ) async {
    var label = 'snapshot 1';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                MotionSwitcher(
                  child: KeyedSubtree(
                    key: const ValueKey('data'),
                    child: SizedBox(height: 80, child: Text(label)),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => label = 'snapshot 2'),
                  child: const Text('Update'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Update'));
    await tester.pump();

    // Dengan key sama, teks baru langsung tampil penuh — tidak ada fade
    // ulang saat snapshot realtime masuk.
    expect(find.text('snapshot 1'), findsNothing);
    expect(find.text('snapshot 2'), findsOneWidget);
    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(MotionSwitcher),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 1);
  });

  testWidgets('Reduce Motion swaps instantly without a switcher', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Scaffold(
          body: MotionSwitcher(
            child: KeyedSubtree(key: ValueKey('data'), child: Text('data')),
          ),
        ),
      ),
    );

    expect(find.text('data'), findsOneWidget);
    expect(find.byType(AnimatedSwitcher), findsNothing);
  });
}
