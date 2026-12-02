import 'package:material_ui/material_ui.dart';

import '../calculator_controller.dart';
import 'fit_text.dart';

/// Expression, live result and errors.
class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({super.key, required this.controller});

  final CalculatorController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final hasError = controller.error != null;
        final primaryColor = hasError ? scheme.error : scheme.onSurface;
        return Semantics(
          liveRegion: true,
          label: '${controller.primaryText}. ${controller.secondaryText}',
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (controller.showsResult || hasError)
                  FitText(
                    controller.secondaryText,
                    key: const Key('secondary'),
                    style: text.titleLarge!.copyWith(
                      color: hasError ? scheme.error : scheme.onSurfaceVariant,
                    ),
                    maxFontSize: 22,
                    minFontSize: 14,
                  ),
                FitText(
                  controller.primaryText,
                  key: const Key('primary'),
                  style: text.displayLarge!.copyWith(
                    color: primaryColor,
                    fontWeight: FontWeight.w300,
                    height: 1.15,
                  ),
                  maxFontSize: 72,
                  minFontSize: 32,
                ),
                if (!controller.showsResult && !hasError)
                  FitText(
                    controller.secondaryText,
                    key: const Key('secondary'),
                    style: text.headlineSmall!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxFontSize: 28,
                    minFontSize: 16,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
