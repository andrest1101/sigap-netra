import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sigap_netra_app/core/theme/design_tokens.dart';
import 'package:sigap_netra_app/core/widgets/motion_page.dart';

void main() {
  testWidgets('standard page transition is short and fades with subtle slide', (
    tester,
  ) async {
    late CustomTransitionPage<void> page;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            page = motionPage<void>(
              context: context,
              key: const ValueKey('motion-page'),
              child: const Text('Destination'),
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(page.transitionDuration, DesignTokens.animationMedium);
    expect(page.reverseTransitionDuration, DesignTokens.animationMedium);
  });

  testWidgets('reduce animations makes page navigation immediate', (
    tester,
  ) async {
    late CustomTransitionPage<void> page;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            page = motionPage<void>(
              context: context,
              key: const ValueKey('motion-page-reduced'),
              child: const Text('Destination'),
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(page.transitionDuration, Duration.zero);
    expect(page.reverseTransitionDuration, Duration.zero);
  });
}
