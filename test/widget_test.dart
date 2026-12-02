import 'package:calculadora/src/app.dart';
import 'package:calculadora/src/calc_key.dart';
import 'package:calculadora/src/calculator_controller.dart';
import 'package:calculadora/src/ui/history_panel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<CalculatorController> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final controller = CalculatorController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(KalkulathorApp(controller: controller));
  return controller;
}

Future<void> tapKeys(WidgetTester tester, List<CalcKey> keys) async {
  for (final key in keys) {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pump();
  }
}

String primaryText(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: find.byKey(const Key('primary')),
        matching: find.byType(Text),
      ),
    )
    .data!;

void main() {
  testWidgets('shows zero and the full keypad on start', (tester) async {
    await pumpApp(tester);
    expect(primaryText(tester), '0');
    for (final key in CalcKey.layout) {
      expect(find.byKey(ValueKey(key)), findsOneWidget);
    }
  });

  testWidgets('computes with precedence when tapping keys', (tester) async {
    await pumpApp(tester);
    await tapKeys(tester, [
      CalcKey.two,
      CalcKey.add,
      CalcKey.three,
      CalcKey.multiply,
      CalcKey.four,
    ]);
    expect(primaryText(tester), '2 + 3 × 4');
    expect(find.text('= 14'), findsOneWidget);

    await tapKeys(tester, [CalcKey.equals]);
    expect(primaryText(tester), '14');
    expect(find.text('2 + 3 × 4 ='), findsOneWidget);
  });

  testWidgets('shows an error when dividing by zero', (tester) async {
    await pumpApp(tester);
    await tapKeys(tester, [
      CalcKey.eight,
      CalcKey.divide,
      CalcKey.zero,
      CalcKey.equals,
    ]);
    expect(primaryText(tester), 'Error');
    expect(find.text('No se puede dividir entre 0'), findsOneWidget);
  });

  testWidgets('accepts input from a physical keyboard', (tester) async {
    await pumpApp(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit9);
    await tester.sendKeyEvent(LogicalKeyboardKey.numpadMultiply);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(primaryText(tester), '27');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(primaryText(tester), '0');
  });

  testWidgets('history opens in a sheet on phones and recalls a result', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapKeys(tester, [
      CalcKey.six,
      CalcKey.multiply,
      CalcKey.seven,
      CalcKey.equals,
      CalcKey.clear,
    ]);
    expect(find.byType(HistoryPanel), findsNothing);

    await tester.tap(find.byKey(const Key('open-history')));
    await tester.pumpAndSettle();
    expect(find.text('6 × 7'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('history-0')));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryPanel), findsNothing);
    expect(primaryText(tester), '42');
  });

  testWidgets('history sits beside the keypad on wide screens', (tester) async {
    await pumpApp(tester, size: const Size(1280, 800));
    expect(find.byType(HistoryPanel), findsOneWidget);
    expect(find.byKey(const Key('open-history')), findsNothing);
    expect(find.text('Sin operaciones todavía'), findsOneWidget);
  });

  testWidgets('fits a small phone and a landscape tablet without overflow', (
    tester,
  ) async {
    for (final size in const [
      Size(320, 568),
      Size(1024, 600),
      Size(600, 400),
    ]) {
      await pumpApp(tester, size: size);
      await tapKeys(tester, List.filled(15, CalcKey.nine));
      expect(tester.takeException(), isNull, reason: 'overflow at $size');
    }
  });

  testWidgets('toggles between dark and light themes', (tester) async {
    await pumpApp(tester);
    expect(find.byTooltip('Tema claro'), findsOneWidget);
    await tester.tap(find.byTooltip('Tema claro'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tema oscuro'), findsOneWidget);
  });
}
