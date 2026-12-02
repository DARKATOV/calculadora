<p align="center">
  <img src="assets/iconapp.png" width="120" alt="Kalkulathor icon">
</p>

<h1 align="center">Kalkulathor</h1>

<p align="center">
  A Material 3 calculator built with Flutter: operator precedence, live results, history and keyboard support.<br>
  <a href="https://darkatov.github.io/calculadora/"><strong>Live demo »</strong></a>
</p>

<p align="center">
  <a href="https://github.com/DARKATOV/calculadora/actions/workflows/ci.yml"><img src="https://github.com/DARKATOV/calculadora/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter" alt="Flutter 3.50">
  <img src="https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart" alt="Dart 3.14">
  <img src="https://img.shields.io/badge/platforms-Android%20·%20iOS%20·%20Web%20·%20Desktop-4F63FF" alt="Platforms">
</p>

| Phone (dark) | Desktop with history | Light theme and errors |
|:---:|:---:|:---:|
| <img src="docs/screenshots/phone-dark.webp" width="240" alt="Typing an expression with a live result"> | <img src="docs/screenshots/desktop-history.webp" width="420" alt="Desktop layout with the history panel"> | <img src="docs/screenshots/phone-light-error.webp" width="240" alt="Division by zero in the light theme"> |

## Features

- **Real expressions with precedence**: `2 + 3 × 4 = 14`, not 20.
- **Live result** under the expression while you type, and chaining from the last result.
- **Handheld-style percent**: `200 + 10% = 220`, `50 × 10% = 5`.
- **Spanish number format** (`1.234,5`), 12 significant digits (`0,1 + 0,2 = 0,3`) and scientific notation for huge or tiny values.
- **Clear errors** instead of crashes: division by zero, overflow.
- **History**: bottom sheet on phones, side panel from 720 px; tap an entry to reuse it.
- **Physical keyboard**: digits, `+ - * x / %`, comma or dot, `Enter`, `Backspace`, `Esc` and the numeric keypad.
- **Responsive and accessible**: fits a 320 px phone or a desktop window, light/dark themes, screen reader labels on every key.

## Architecture

```text
lib/
├── main.dart
└── src/
    ├── engine/                    # Pure Dart, no Flutter imports
    │   ├── tokens.dart            # Number, operator and percent tokens
    │   ├── expression.dart        # Immutable expression edited key by key
    │   ├── evaluator.dart         # Recursive descent parser with precedence
    │   └── number_format.dart     # Spanish formatting and rounding
    ├── calc_key.dart              # Keypad keys and keyboard mapping
    ├── calculator_controller.dart # ChangeNotifier: display, preview, history
    ├── app.dart                   # MaterialApp and theme switching
    └── ui/                        # Display, keypad, history panel, theme
```

The engine never sees widgets: an `Expression` is a list of tokens that each key press turns into a new, always well-formed expression (one decimal separator per number, no leading zeros, a new operator replaces the previous one). The evaluator follows this grammar:

```text
expression := term (('+' | '−') term)*
term       := factor (('×' | '÷') factor)*
factor     := number '%'?
```

`CalculatorController` turns key presses into display text, previews and history entries, and the UI only listens to it. This keeps the logic covered by fast unit tests and the widgets thin.

## Getting started

Requires [Flutter 3.50](https://docs.flutter.dev/get-started/install) (Dart 3.14).

```bash
flutter pub get
flutter run -d chrome      # or android, ios, linux, macos, windows
```

## Quality

```bash
flutter analyze            # strict casts, inference and raw types
flutter test               # engine, controller and widget tests
```

CI runs formatting, analysis and tests on every pull request, and publishes the web build to GitHub Pages on every push to `main`.

## History

First built in 2023 as a Flutter learning project with all the logic inside one widget. Rewritten in 2026 for Flutter 3.50: a tested engine, Material 3 (now the separate `material_ui` package), a responsive layout, history and keyboard support.

---

Made by **Ato Pérez** · [atoperez.dev](https://atoperez.dev) · [Ato Labs](https://atolabsofficial.com)
