import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/core/widgets/press_scale.dart';

void main() {
  Widget buildSubject({bool enabled = true, bool reduceMotion = false}) {
    return MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child!,
      ),
      home: Scaffold(
        body: Center(
          child: PressScale(
            enabled: enabled,
            child: Material(
              color: Colors.indigo,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: enabled ? () {} : null,
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Kirim'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double scaleOf(WidgetTester tester) {
    return tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
  }

  testWidgets('mengecil saat ditekan lalu kembali saat dilepas', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    expect(scaleOf(tester), 1);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Kirim')),
    );
    await tester.pump();
    expect(scaleOf(tester), lessThan(1));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(scaleOf(tester), 1);
  });

  testWidgets('tidak mengecil saat nonaktif atau Reduce Motion', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject(enabled: false));
    var gesture = await tester.startGesture(
      tester.getCenter(find.text('Kirim')),
    );
    await tester.pump();
    expect(scaleOf(tester), 1);
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.pumpWidget(buildSubject(reduceMotion: true));
    gesture = await tester.startGesture(tester.getCenter(find.text('Kirim')));
    await tester.pump();
    expect(scaleOf(tester), 1);
    await gesture.up();
  });
}
