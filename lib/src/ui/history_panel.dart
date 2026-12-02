import 'package:material_ui/material_ui.dart';

import '../calculator_controller.dart';

/// Past calculations; tapping one reuses its result.
class HistoryPanel extends StatelessWidget {
  const HistoryPanel({super.key, required this.controller, this.onRecall});

  final CalculatorController controller;

  /// Called after a result is recalled (closes the bottom sheet on mobile).
  final VoidCallback? onRecall;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final entries = controller.history;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Historial',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: entries.isEmpty ? null : controller.clearHistory,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Borrar'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: entries.isEmpty
                  ? Center(
                      child: Text(
                        'Sin operaciones todavía',
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return ListTile(
                          key: ValueKey('history-$index'),
                          title: Text(
                            entry.expression,
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          subtitle: Text(
                            '= ${entry.formattedValue}',
                            textAlign: TextAlign.end,
                            style: theme.textTheme.titleLarge,
                          ),
                          onTap: () {
                            controller.recall(entry);
                            onRecall?.call();
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
