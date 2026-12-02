import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application/main.dart';

void main() {
  testWidgets('calculates a sum', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const ValueKey('calculator_2')));
    await tester.tap(find.byKey(const ValueKey('calculator_+')));
    await tester.tap(find.byKey(const ValueKey('calculator_3')));
    await tester.tap(find.byKey(const ValueKey('calculator_=')));
    await tester.pump();

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );
    expect(display.data, '5');
  });

  testWidgets('shows an error when dividing by zero', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const ValueKey('calculator_8')));
    await tester.tap(find.byKey(const ValueKey('calculator_÷')));
    await tester.tap(find.byKey(const ValueKey('calculator_0')));
    await tester.tap(find.byKey(const ValueKey('calculator_=')));
    await tester.pump();

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );
    expect(display.data, 'Error');
  });

  testWidgets('backspace removes the last digit', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const ValueKey('calculator_4')));
    await tester.tap(find.byKey(const ValueKey('calculator_2')));
    await tester.tap(find.byKey(const ValueKey('calculator_⌫')));
    await tester.pump();

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );
    expect(display.data, '4');
  });

  testWidgets('memory can store and recall a value', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const ValueKey('calculator_8')));
    await tester.tap(find.byKey(const ValueKey('calculator_M+')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('calculator_AC')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('calculator_MR')));
    await tester.pump();

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );
    expect(display.data, '8');
  });

  testWidgets('history restores a previous result', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const ValueKey('calculator_2')));
    await tester.tap(find.byKey(const ValueKey('calculator_+')));
    await tester.tap(find.byKey(const ValueKey('calculator_3')));
    await tester.tap(find.byKey(const ValueKey('calculator_=')));
    await tester.tap(find.byKey(const ValueKey('calculator_history')));
    await tester.pumpAndSettle();

    expect(find.text('2 + 3'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('history_0')));
    await tester.pumpAndSettle();

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );
    expect(display.data, '5');
  });

  testWidgets('calculates sine in degree mode', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const ValueKey('calculator_3')));
    await tester.tap(find.byKey(const ValueKey('calculator_0')));
    await tester.tap(find.byKey(const ValueKey('calculator_scientific')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scientific_sin')));
    await tester.pumpAndSettle();

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );
    expect(display.data, '0.5');
  });

  testWidgets('square root is available in the scientific panel', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const ValueKey('calculator_8')));
    await tester.tap(find.byKey(const ValueKey('calculator_1')));
    await tester.tap(find.byKey(const ValueKey('calculator_scientific')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scientific_√')));
    await tester.pumpAndSettle();

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );
    expect(display.data, '9');
  });

  testWidgets('angle mode can be switched to radians', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const ValueKey('calculator_angle_mode')));
    await tester.pump();
    expect(find.text('RAD'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('calculator_1')));
    await tester.tap(find.byKey(const ValueKey('calculator_scientific')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scientific_sin')));
    await tester.pumpAndSettle();

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator_display')),
    );
    expect(display.data, '0.8414709848');
  });
}
