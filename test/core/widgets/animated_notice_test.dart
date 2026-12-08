import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/widgets/animated_notice.dart';

void main() {
  testWidgets('notice muncul lalu hilang tanpa meninggalkan ruang', (
    tester,
  ) async {
    var show = false;
    late StateSetter setState;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return Column(
                children: [
                  AnimatedNotice(
                    child: show ? const Text('Mode luring') : null,
                  ),
                  const Expanded(child: SizedBox.expand()),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Mode luring'), findsNothing);

    setState(() => show = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Mode luring'), findsOneWidget);

    setState(() => show = false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Mode luring'), findsNothing);
  });

  testWidgets('Reduce Motion menampilkan notice langsung', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Scaffold(body: AnimatedNotice(child: Text('Mode luring'))),
      ),
    );

    expect(find.text('Mode luring'), findsOneWidget);
  });
}
