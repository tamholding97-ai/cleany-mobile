import 'package:cleany/core/widgets/otp_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onCompleted,
    TextEditingController? controller,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: OtpInput(
            autofocus: false,
            controller: controller,
            onChanged: onChanged,
            onCompleted: onCompleted,
          ),
        ),
      ),
    ),
  );

  testWidgets('one field, drawn as a box per digit', (tester) async {
    await pump(tester);
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), '25');
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('completes at the fourth digit', (tester) async {
    String? done;
    await pump(tester, onCompleted: (v) => done = v);
    await tester.enterText(find.byType(TextField), '258');
    expect(done, isNull);
    await tester.enterText(find.byType(TextField), '2580');
    expect(done, '2580');
  });

  testWidgets('clearing the controller empties the boxes', (tester) async {
    final controller = TextEditingController(text: '2580');
    addTearDown(controller.dispose);
    await pump(tester, controller: controller);
    expect(find.text('2'), findsOneWidget);
    controller.text = '';
    await tester.pump();
    expect(find.text('2'), findsNothing);
  });
}
