import 'package:material_ui/material_ui.dart';

class CalculatorMemoryControls extends StatelessWidget {
  const CalculatorMemoryControls({
    required this.hasMemory,
    required this.onKeyPressed,
    super.key,
  });

  final bool hasMemory;
  final ValueChanged<String> onKeyPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          _MemoryButton(
            label: 'MC',
            enabled: hasMemory,
            onPressed: onKeyPressed,
          ),
          _MemoryButton(
            label: 'MR',
            enabled: hasMemory,
            onPressed: onKeyPressed,
          ),
          _MemoryButton(label: 'M+', enabled: true, onPressed: onKeyPressed),
          _MemoryButton(label: 'M−', enabled: true, onPressed: onKeyPressed),
        ],
      ),
    );
  }
}

class _MemoryButton extends StatelessWidget {
  const _MemoryButton({
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final ValueChanged<String> onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: TextButton(
          key: ValueKey('calculator_$label'),
          onPressed: enabled ? () => onPressed(label) : null,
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
}

class CalculatorKeypad extends StatelessWidget {
  const CalculatorKeypad({required this.onKeyPressed, super.key});

  final ValueChanged<String> onKeyPressed;

  @override
  Widget build(BuildContext context) {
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

  Widget _buildRow(List<String> labels) {
    return Expanded(
      child: Row(children: labels.map((label) => _buildKey(label)).toList()),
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
              onTap: () => onKeyPressed(label),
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
}
