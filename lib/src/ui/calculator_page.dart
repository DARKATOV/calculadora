import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../calc_key.dart';
import '../calculator_controller.dart';
import 'display.dart';
import 'history_panel.dart';
import 'keypad.dart';

/// Layout breakpoint: from this width the history sits beside the keypad.
const double wideLayoutBreakpoint = 720;

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({
    super.key,
    this.controller,
    required this.isDark,
    required this.onToggleTheme,
  });

  final CalculatorController? controller;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  late final CalculatorController _controller =
      widget.controller ?? CalculatorController();
  final FocusNode _focusNode = FocusNode(debugLabel: 'calculator');

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = switch (event.logicalKey) {
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter => CalcKey.equals,
      LogicalKeyboardKey.backspace => CalcKey.backspace,
      LogicalKeyboardKey.escape || LogicalKeyboardKey.delete => CalcKey.clear,
      LogicalKeyboardKey.numpadAdd => CalcKey.add,
      LogicalKeyboardKey.numpadSubtract => CalcKey.subtract,
      LogicalKeyboardKey.numpadMultiply => CalcKey.multiply,
      LogicalKeyboardKey.numpadDivide => CalcKey.divide,
      LogicalKeyboardKey.numpadDecimal => CalcKey.decimal,
      _ =>
        event.character == null
            ? null
            : CalcKey.fromCharacter(event.character!),
    };
    if (key == null) return KeyEventResult.ignored;
    _controller.press(key);
    return KeyEventResult.handled;
  }

  void _openHistory() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * 0.6,
        child: HistoryPanel(
          controller: _controller,
          onRecall: () => Navigator.of(sheetContext).pop(),
        ),
      ),
    ).whenComplete(_focusNode.requestFocus);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= wideLayoutBreakpoint;
    final calculator = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 2,
              child: CalculatorDisplay(controller: _controller),
            ),
            Expanded(flex: 5, child: Keypad(onKey: _controller.press)),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulathor'),
        actions: [
          IconButton(
            tooltip: widget.isDark ? 'Tema claro' : 'Tema oscuro',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          if (!wide)
            IconButton(
              key: const Key('open-history'),
              tooltip: 'Historial',
              onPressed: _openHistory,
              icon: const Icon(Icons.history),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Focus(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: _onKeyEvent,
          child: wide
              ? Row(
                  children: [
                    Expanded(child: calculator),
                    const VerticalDivider(width: 1),
                    SizedBox(
                      width: 340,
                      child: HistoryPanel(controller: _controller),
                    ),
                  ],
                )
              : calculator,
        ),
      ),
    );
  }
}
