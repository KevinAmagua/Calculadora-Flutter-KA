import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF67E8C0);

    return MaterialApp(
      title: 'Calculadora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accentColor,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0A1020),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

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
    const functions = ['sin', 'cos', 'tan', '√', 'x²', '1/x', 'log', 'ln'];
    const constants = ['π', 'e', '10ˣ', '|x|'];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        decoration: const BoxDecoration(
          color: Color(0xFF171F31),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Funciones científicas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    _useDegrees ? 'Ángulos en grados' : 'Ángulos en radianes',
                    style: const TextStyle(
                      color: Color(0xFF95A4BA),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.55,
                children: [
                  for (final function in functions)
                    _buildScientificButton(
                      function,
                      onPressed: () {
                        _applyScientific(function);
                        Navigator.pop(sheetContext);
                      },
                    ),
                  for (final constant in constants)
                    _buildScientificButton(
                      constant,
                      onPressed: () {
                        if (constant == 'π' || constant == 'e') {
                          _setConstant(constant);
                        } else {
                          _applyScientific(constant);
                        }
                        Navigator.pop(sheetContext);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScientificButton(
    String label, {
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: FilledButton(
        key: ValueKey('scientific_$label'),
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF253753),
          foregroundColor: const Color(0xFF9AF3D7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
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
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        height: 440,
        decoration: const BoxDecoration(
          color: Color(0xFF171F31),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 14, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Historial',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (_history.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(_history.clear);
                          Navigator.pop(sheetContext);
                        },
                        child: const Text('Borrar'),
                      ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _history.isEmpty
                    ? Center(
                        child: Text(
                          'Tus operaciones aparecerán aquí',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        itemCount: _history.length,
                        separatorBuilder: (_, _) => Divider(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                        itemBuilder: (context, index) {
                          final entry = _history[index];
                          return Material(
                            color: Colors.transparent,
                            child: ListTile(
                              key: ValueKey('history_$index'),
                              title: Text(
                                entry.expression,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.65),
                                ),
                              ),
                              subtitle: Text(
                                _formatNumber(entry.result),
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  color: Color(0xFF67E8C0),
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onTap: () {
                                setState(() {
                                  _display = _formatNumber(entry.result);
                                  _expression = '${entry.expression} =';
                                  _storedValue = null;
                                  _pendingOperator = null;
                                  _startNewNumber = true;
                                  _hasError = false;
                                });
                                Navigator.pop(sheetContext);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMemoryButton(String label) {
    final enabled = label == 'MC' || label == 'MR'
        ? _memoryValue != null
        : true;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: TextButton(
          key: ValueKey('calculator_$label'),
          onPressed: enabled ? () => _pressKey(label) : null,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF88A5C2),
            disabledForegroundColor: const Color(0xFF445065),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _buildKey(String label, {int flex = 1}) {
    final isOperator = const {'+', '−', '×', '÷'}.contains(label);
    final isUtility = const {'AC', '⌫', '±', '%'}.contains(label);
    final color = isOperator
        ? const Color(0xFF253753)
        : isUtility
        ? const Color(0xFF202A3D)
        : const Color(0xFF172237);
    final borderRadius = BorderRadius.circular(20);

    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Container(
          decoration: BoxDecoration(
            gradient: label == '='
                ? const LinearGradient(
                    colors: [Color(0xFF73F0C8), Color(0xFF43BFAE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: label == '=' ? null : color,
            borderRadius: borderRadius,
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: ValueKey('calculator_$label'),
              onTap: () => _pressKey(label),
              borderRadius: borderRadius,
              child: Center(
                child: label == '⌫'
                    ? Icon(
                        Icons.backspace_outlined,
                        color: Colors.white.withValues(alpha: 0.88),
                        size: 22,
                      )
                    : Text(
                        label,
                        style: TextStyle(
                          color: label == '='
                              ? const Color(0xFF08251F)
                              : Colors.white,
                          fontSize: label.length > 1 ? 18 : 25,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(List<String> labels) {
    return Expanded(
      child: Row(children: labels.map((label) => _buildKey(label)).toList()),
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        _buildRow(['AC', '⌫', '%', '÷']),
        _buildRow(['7', '8', '9', '×']),
        _buildRow(['4', '5', '6', '−']),
        _buildRow(['1', '2', '3', '+']),
        Expanded(
          child: Row(
            children: [
              _buildKey('±'),
              _buildKey('0', flex: 2),
              _buildKey('.'),
              _buildKey('='),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B1221), Color(0xFF111C31), Color(0xFF0B1020)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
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
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFF67E8C0)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.calculate_outlined,
                            color: Color(0xFF67E8C0),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CALCULADORA',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.8,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Simple y precisa',
                                style: TextStyle(
                                  color: Color(0xFF8998AF),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          key: const ValueKey('calculator_angle_mode'),
                          onPressed: _toggleAngleMode,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF67E8C0),
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.06,
                            ),
                            minimumSize: const Size(48, 40),
                          ),
                          child: Text(_useDegrees ? 'DEG' : 'RAD'),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          key: const ValueKey('calculator_scientific'),
                          onPressed: _showScientificPanel,
                          tooltip: 'Funciones científicas',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.06,
                            ),
                          ),
                          icon: const Icon(Icons.science_outlined),
                        ),
                        IconButton(
                          key: const ValueKey('calculator_history'),
                          onPressed: _showHistory,
                          tooltip: 'Historial',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.06,
                            ),
                          ),
                          icon: const Icon(Icons.history_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      flex: 3,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1A2940), Color(0xFF172238)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                if (_memoryValue != null)
                                  const Text(
                                    'M',
                                    style: TextStyle(
                                      color: Color(0xFF67E8C0),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                const Spacer(),
                                Expanded(
                                  flex: 8,
                                  child: Text(
                                    _expression,
                                    textAlign: TextAlign.right,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF95A4BA),
                                      fontSize: 17,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  _display,
                                  key: const ValueKey('calculator_display'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 50,
                                    fontWeight: FontWeight.w300,
                                    letterSpacing: -1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 42,
                      child: Row(
                        children: [
                          _buildMemoryButton('MC'),
                          _buildMemoryButton('MR'),
                          _buildMemoryButton('M+'),
                          _buildMemoryButton('M−'),
                        ],
                      ),
                    ),
                    Expanded(flex: 5, child: _buildKeypad()),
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

class CalculationEntry {
  const CalculationEntry(this.expression, this.result);

  final String expression;
  final double result;
}
