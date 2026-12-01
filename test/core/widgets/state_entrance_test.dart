import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/core/widgets/state_entrance.dart';

void main() {
  testWidgets('content enters once, then remains settled through rebuilds', (
    tester,
  ) async {
    var rebuild = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Column(
              children: [
                Text('rebuild ${rebuild++}'),
                const StateEntrance(child: Text('Content')),
                TextButton(
                  onPressed: () => setState(() {}),
                  child: const Text('Rebuild'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));
    final settledOpacity = tester.widget<Opacity>(
      find.ancestor(of: find.text('Content'), matching: find.byType(Opacity)),
    );
    expect(settledOpacity.opacity, 1);

    await tester.tap(find.text('Rebuild'));
    await tester.pump();
    final afterRebuild = tester.widget<Opacity>(
      find.ancestor(of: find.text('Content'), matching: find.byType(Opacity)),
    );
    expect(afterRebuild.opacity, 1);
  });

  testWidgets('Reduce Motion renders content immediately', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Scaffold(body: StateEntrance(child: Text('Content'))),
      ),
    );

    expect(find.text('Content'), findsOneWidget);
    expect(find.byType(Opacity), findsNothing);
  });
}
