import 'package:material_ui/material_ui.dart';

import 'calculator_controller.dart';
import 'ui/calculator_page.dart';
import 'ui/theme.dart';

/// Root widget: theming plus the calculator page.
class KalkulathorApp extends StatefulWidget {
  const KalkulathorApp({super.key, this.controller});

  /// Injected in tests; a new controller is created otherwise.
  final CalculatorController? controller;

  @override
  State<KalkulathorApp> createState() => _KalkulathorAppState();
}

class _KalkulathorAppState extends State<KalkulathorApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() => setState(() {
    _themeMode = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kalkulathor',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: _themeMode,
      home: CalculatorPage(
        controller: widget.controller,
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
