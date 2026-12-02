import 'package:flutter/foundation.dart';

import 'calc_key.dart';
import 'engine/evaluator.dart';
import 'engine/expression.dart';
import 'engine/number_format.dart';
import 'engine/tokens.dart';

/// A finished calculation kept in the history.
@immutable
final class HistoryEntry {
  const HistoryEntry({required this.expression, required this.value});

  /// Formatted expression, e.g. `2 + 3 × 4`.
  final String expression;

  /// Computed result.
  final double value;

  String get formattedValue => NumberFormatter.format(value);
}

/// State of the calculator: what is typed, the live result and the history.
class CalculatorController extends ChangeNotifier {
  CalculatorController({this.historyLimit = 50});

  /// Maximum number of history entries kept.
  final int historyLimit;

  Expression _expression = Expression.empty;
  HistoryEntry? _lastEvaluation;
  EvaluationError? _error;
  final List<HistoryEntry> _history = [];

  /// Current expression.
  Expression get expression => _expression;

  /// Most recent calculations first.
  List<HistoryEntry> get history => List.unmodifiable(_history.reversed);

  /// Error of the last `=`, if it failed.
  EvaluationError? get error => _error;

  /// Whether the screen shows the result of `=`.
  bool get showsResult => _lastEvaluation != null;

  /// Small line above the main display.
  String get secondaryText {
    if (_error != null) return _error!.message;
    if (_lastEvaluation != null) return '${_lastEvaluation!.expression} =';
    final preview = _preview();
    return preview == null ? '' : '= $preview';
  }

  /// Main display: the expression being typed or the last result.
  String get primaryText {
    if (_error != null) return 'Error';
    if (_expression.isEmpty) return '0';
    return _expression.format();
  }

  /// Handles a key press.
  void press(CalcKey key) {
    if (_error != null && key != CalcKey.backspace) {
      _error = null;
      _expression = Expression.empty;
    }
    switch (key) {
      case CalcKey.clear:
        _expression = Expression.empty;
        _lastEvaluation = null;
      case CalcKey.backspace:
        _error = null;
        _expression = _lastEvaluation != null
            ? Expression.empty
            : _expression.backspace();
        _lastEvaluation = null;
      case CalcKey.equals:
        _evaluate();
        notifyListeners();
        return;
      case CalcKey.percent:
        _edit((e) => e.appendPercent());
      case CalcKey.toggleSign:
        _edit((e) => e.toggleSign());
      case CalcKey.decimal:
        _edit((e) => e.appendDecimal());
      case CalcKey(:final operator?):
        final start = _expression.isEmpty && _history.isNotEmpty
            ? Expression([NumberToken.fromValue(_history.last.value)])
            : _expression;
        _expression = start.appendOperator(operator);
        _lastEvaluation = null;
      default:
        _edit((e) => e.appendDigit(key.label));
    }
    notifyListeners();
  }

  /// Starts a new expression from a previous result.
  void recall(HistoryEntry entry) {
    _error = null;
    _lastEvaluation = null;
    _expression = Expression([NumberToken.fromValue(entry.value)]);
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    notifyListeners();
  }

  void _edit(Expression Function(Expression) change) {
    _expression = change(_expression);
    _lastEvaluation = null;
  }

  void _evaluate() {
    final target = _expression.evaluable;
    if (target.isEmpty || !target.hasOperation) return;
    try {
      final value = evaluate(target.tokens);
      final entry = HistoryEntry(expression: target.format(), value: value);
      _history.add(entry);
      if (_history.length > historyLimit) _history.removeAt(0);
      _lastEvaluation = entry;
      _expression = Expression([NumberToken.fromValue(value)]);
    } on EvaluationException catch (e) {
      _error = e.error;
      _lastEvaluation = null;
    }
  }

  String? _preview() {
    final target = _expression.evaluable;
    if (!target.hasOperation) return null;
    try {
      return NumberFormatter.format(evaluate(target.tokens));
    } on EvaluationException {
      return null;
    }
  }
}
