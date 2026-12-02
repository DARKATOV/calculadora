import 'package:material_ui/material_ui.dart';

/// Brand colour taken from the app icon.
const Color seedColor = Color(0xFF4F63FF);

/// Near-black background shared with atoperez.dev.
const Color inkColor = Color(0xFF0E0E10);

ThemeData buildTheme(Brightness brightness) {
  var scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );
  if (brightness == Brightness.dark) {
    scheme = scheme.copyWith(surface: inkColor);
  }
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
  );
}
