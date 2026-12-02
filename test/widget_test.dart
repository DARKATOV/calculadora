import 'package:calculadora/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app starts showing zero', (tester) async {
    tester.view.physicalSize = const Size(1440, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    expect(find.text('0'), findsWidgets);
  });
}
