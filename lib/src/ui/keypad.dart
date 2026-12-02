import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../calc_key.dart';

/// Five rows of four keys that stretch to the available space.
class Keypad extends StatelessWidget {
  const Keypad({super.key, required this.onKey});

  final ValueChanged<CalcKey> onKey;

  static const double gap = 10;

  @override
  Widget build(BuildContext context) {
    const keys = CalcKey.layout;
    return Padding(
      padding: const EdgeInsets.all(gap),
      child: Column(
        children: [
          for (var row = 0; row < keys.length ~/ 4; row++)
            Expanded(
              child: Row(
                children: [
                  for (final key in keys.skip(row * 4).take(4))
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(gap / 2),
                        child: _KeyButton(calcKey: key, onKey: onKey),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({required this.calcKey, required this.onKey});

  final CalcKey calcKey;
  final ValueChanged<CalcKey> onKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (calcKey.kind) {
      KeyKind.digit => (scheme.surfaceContainerHigh, scheme.onSurface),
      KeyKind.function => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      KeyKind.operator => (scheme.primaryContainer, scheme.onPrimaryContainer),
      KeyKind.equals => (scheme.primary, scheme.onPrimary),
      KeyKind.clear => (scheme.errorContainer, scheme.onErrorContainer),
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        return Semantics(
          button: true,
          label: calcKey.semanticLabel,
          excludeSemantics: true,
          child: Material(
            color: background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(side * 0.32),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey(calcKey),
              onTap: () {
                HapticFeedback.selectionClick();
                onKey(calcKey);
              },
              child: Center(
                child: Text(
                  calcKey.label,
                  style: TextStyle(
                    color: foreground,
                    fontSize: (side * 0.4).clamp(16, 34),
                    fontWeight: calcKey.kind == KeyKind.digit
                        ? FontWeight.w400
                        : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
