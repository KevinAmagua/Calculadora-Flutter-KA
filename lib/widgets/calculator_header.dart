import 'package:material_ui/material_ui.dart';

class CalculatorHeader extends StatelessWidget {
  const CalculatorHeader({
    required this.useDegrees,
    required this.onToggleAngleMode,
    required this.onScientificPressed,
    required this.onHistoryPressed,
    super.key,
  });

  final bool useDegrees;
  final VoidCallback onToggleAngleMode;
  final VoidCallback onScientificPressed;
  final VoidCallback onHistoryPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFF67E8C0).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.calculate_outlined, color: Color(0xFF67E8C0)),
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
                style: TextStyle(color: Color(0xFF8998AF), fontSize: 12),
              ),
            ],
          ),
        ),
        TextButton(
          key: const ValueKey('calculator_angle_mode'),
          onPressed: onToggleAngleMode,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF67E8C0),
            backgroundColor: Colors.white.withValues(alpha: 0.06),
            minimumSize: const Size(48, 40),
          ),
          child: Text(useDegrees ? 'DEG' : 'RAD'),
        ),
        const SizedBox(width: 4),
        IconButton(
          key: const ValueKey('calculator_scientific'),
          onPressed: onScientificPressed,
          tooltip: 'Funciones científicas',
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.06),
          ),
          icon: const Icon(Icons.science_outlined),
        ),
        IconButton(
          key: const ValueKey('calculator_history'),
          onPressed: onHistoryPressed,
          tooltip: 'Historial',
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.06),
          ),
          icon: const Icon(Icons.history_rounded),
        ),
      ],
    );
  }
}
