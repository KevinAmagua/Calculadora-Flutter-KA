import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/calculation_entry.dart';
import '../widgets/calculation_history_sheet.dart';
import '../widgets/calculator_display.dart';
import '../widgets/calculator_header.dart';
import '../widgets/calculator_keypad.dart';
import '../widgets/scientific_functions_sheet.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  String _expression = '';
  double? _storedValue;
  String? _pendingOperator;
  double? _memoryValue;
  bool _useDegrees = true;
  bool _startNewNumber = true;
  bool _hasError = false;
  final List<CalculationEntry> _history = [];

  void _pressKey(String key) {
    switch (key) {
      case 'AC':
        _clear();
      case '⌫':
        _backspace();
      case '±':
        _toggleSign();
      case '%':
        _percent();
      case '.':
        _addDecimalPoint();
      case '=':
        _calculate();
      case '+':
      case '−':
      case '×':
      case '÷':
        _chooseOperator(key);
      case 'MC':
        _clearMemory();
      case 'MR':
        _recallMemory();
      case 'M+':
        _changeMemory(1);
      case 'M−':
        _changeMemory(-1);
      default:
        _inputDigit(key);
    }
  }

  void _clear() {
    setState(() {
      _display = '0';
      _expression = '';
      _storedValue = null;
      _pendingOperator = null;
      _startNewNumber = true;
      _hasError = false;
    });
  }

  void _inputDigit(String digit) {
    setState(() {
      if (_hasError || _startNewNumber) {
        _display = digit;
        if (_hasError || _pendingOperator == null) _expression = '';
        _hasError = false;
        _startNewNumber = false;
        return;
      }

      if (_display.length < 14) {
        _display = _display == '0' ? digit : '$_display$digit';
      }
    });
  }

  void _addDecimalPoint() {
    setState(() {
      if (_hasError || _startNewNumber) {
        _display = '0.';
        if (_hasError || _pendingOperator == null) _expression = '';
        _hasError = false;
        _startNewNumber = false;
      } else if (!_display.contains('.')) {
        _display = '$_display.';
      }
    });
  }

  void _backspace() {
    setState(() {
      if (_hasError) {
        _display = '0';
        _expression = '';
        _hasError = false;
        _startNewNumber = true;
        return;
      }

      final shortened = _display.substring(0, _display.length - 1);
      _display = shortened.isEmpty || shortened == '-' ? '0' : shortened;
      _startNewNumber = false;
    });
  }

  void _toggleSign() {
    if (_hasError || _display == '0') return;

    setState(() {
      _display = _display.startsWith('-')
          ? _display.substring(1)
          : '-$_display';
      _startNewNumber = false;
    });
  }

  void _percent() {
    if (_hasError) return;

    final value = double.tryParse(_display);
    if (value == null) return;

    setState(() {
      _display = _formatNumber(value / 100);
      _startNewNumber = false;
    });
  }

  void _clearMemory() {
    setState(() => _memoryValue = null);
  }

  void _recallMemory() {
    if (_memoryValue == null) return;

    setState(() {
      _display = _formatNumber(_memoryValue!);
      if (_pendingOperator == null) _expression = '';
      _hasError = false;
      _startNewNumber = false;
    });
  }

  void _changeMemory(int direction) {
    if (_hasError) return;
    final value = double.tryParse(_display);
    if (value == null) return;

    setState(() {
      _memoryValue = (_memoryValue ?? 0) + direction * value;
    });
  }

  void _toggleAngleMode() {
    setState(() => _useDegrees = !_useDegrees);
  }

  void _setConstant(String symbol) {
    final value = symbol == 'π' ? math.pi : math.e;
    setState(() {
      _display = _formatNumber(value);
      if (_pendingOperator == null) {
        _expression = symbol;
      }
      _hasError = false;
      _startNewNumber = _pendingOperator == null;
    });
  }

  void _applyScientific(String function) {
    if (_hasError) return;

    final value = double.tryParse(_display);
    if (value == null) return;

    final angle = _useDegrees ? value * math.pi / 180 : value;
    final result = switch (function) {
      'sin' => math.sin(angle),
      'cos' => math.cos(angle),
      'tan' => math.cos(angle).abs() < 1e-12 ? null : math.tan(angle),
      '√' => value < 0 ? null : math.sqrt(value),
      'x²' => value * value,
      '1/x' => value == 0 ? null : 1 / value,
      'log' => value <= 0 ? null : math.log(value) / math.ln10,
      'ln' => value <= 0 ? null : math.log(value),
      '10ˣ' => math.pow(10, value).toDouble(),
      '|x|' => value.abs(),
      _ => null,
    };

    setState(() {
      if (result == null || !result.isFinite) {
        _expression = '$function($_display)';
        _showError();
        return;
      }

      final expression = '$function($_display)';
      if (_pendingOperator == null) {
        _expression = expression;
        _history.insert(0, CalculationEntry(expression, result));
        if (_history.length > 20) _history.removeLast();
      } else {
        _expression = '$_expression $expression';
      }
      _display = _formatNumber(result.abs() < 1e-12 ? 0 : result);
      _startNewNumber = _pendingOperator == null;
    });
  }

  void _showScientificPanel() {
    ScientificFunctionsSheet.show(
      context: context,
      useDegrees: _useDegrees,
      onFunctionSelected: _applyScientific,
      onConstantSelected: _setConstant,
    );
  }

  void _chooseOperator(String operator) {
    if (_hasError) return;

    final currentValue = double.tryParse(_display);
    if (currentValue == null) return;

    setState(() {
      if (_pendingOperator != null && !_startNewNumber) {
        final result = _applyOperator(
          _storedValue!,
          currentValue,
          _pendingOperator!,
        );
        if (result == null) {
          _showError();
          return;
        }
        _storedValue = result;
        _display = _formatNumber(result);
      } else {
        _storedValue = currentValue;
      }

      _pendingOperator = operator;
      _expression = '${_formatNumber(_storedValue!)} $operator';
      _startNewNumber = true;
    });
  }

  void _calculate() {
    if (_hasError || _pendingOperator == null || _storedValue == null) return;

    final rightValue = double.tryParse(_display);
    if (rightValue == null) return;

    setState(() {
      final leftValue = _storedValue!;
      final operator = _pendingOperator!;
      final result = _applyOperator(leftValue, rightValue, operator);
      if (result == null) {
        _expression =
            '${_formatNumber(leftValue)} $operator '
            '${_formatNumber(rightValue)} =';
        _showError();
        return;
      }

      final expression =
          '${_formatNumber(leftValue)} $operator '
          '${_formatNumber(rightValue)}';
      _expression = '$expression =';
      _display = _formatNumber(result);
      _history.insert(0, CalculationEntry(expression, result));
      if (_history.length > 20) _history.removeLast();
      _storedValue = null;
      _pendingOperator = null;
      _startNewNumber = true;
    });
  }

  double? _applyOperator(double left, double right, String operator) {
    final result = switch (operator) {
      '+' => left + right,
      '−' => left - right,
      '×' => left * right,
      '÷' => right == 0 ? null : left / right,
      _ => null,
    };

    return result != null && result.isFinite ? result : null;
  }

  void _showError() {
    _display = 'Error';
    _storedValue = null;
    _pendingOperator = null;
    _startNewNumber = true;
    _hasError = true;
  }

  String _formatNumber(double value) {
    if (value == 0) return '0';

    final formatted = value.toStringAsPrecision(10);
    if (!formatted.contains('.')) return formatted;

    return formatted
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  void _showHistory() {
    CalculationHistorySheet.show(
      context: context,
      entries: _history,
      formatNumber: _formatNumber,
      onClear: () => setState(_history.clear),
      onEntrySelected: _selectHistoryEntry,
    );
  }

  void _selectHistoryEntry(CalculationEntry entry) {
    setState(() {
      _display = _formatNumber(entry.result);
      _expression = '${entry.expression} =';
      _storedValue = null;
      _pendingOperator = null;
      _startNewNumber = true;
      _hasError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold( //
      body: Container( //
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B1221), Color(0xFF111C31), Color(0xFF0B1020)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack( // 
          children: [
            Positioned(
              top: -110,
              right: -90,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF67E8C0).withValues(alpha: 0.06),
                ),
              ),
            ),
            SafeArea( //
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column( //
                  children: [
                    CalculatorHeader(
                      useDegrees: _useDegrees,
                      onToggleAngleMode: _toggleAngleMode,
                      onScientificPressed: _showScientificPanel,
                      onHistoryPressed: _showHistory,
                    ),
                    const SizedBox(height: 12),
                    Expanded(  //
                      flex: 3,
                      child: CalculatorDisplay(
                        expression: _expression,
                        display: _display,
                        hasMemory: _memoryValue != null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    CalculatorMemoryControls(
                      hasMemory: _memoryValue != null,
                      onKeyPressed: _pressKey,
                    ),
                    Expanded(
                      flex: 5,
                      child: CalculatorKeypad(onKeyPressed: _pressKey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
