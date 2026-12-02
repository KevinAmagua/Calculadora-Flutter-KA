import 'package:material_ui/material_ui.dart';

class ScientificFunctionsSheet {
  static void show({
    required BuildContext context,
    required bool useDegrees,
    required ValueChanged<String> onFunctionSelected,
    required ValueChanged<String> onConstantSelected,
  }) {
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
                    useDegrees ? 'Ángulos en grados' : 'Ángulos en radianes',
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
                    _ScientificFunctionButton(
                      label: function,
                      onPressed: () {
                        onFunctionSelected(function);
                        Navigator.pop(sheetContext);
                      },
                    ),
                  for (final constant in constants)
                    _ScientificFunctionButton(
                      label: constant,
                      onPressed: () {
                        if (constant == 'π' || constant == 'e') {
                          onConstantSelected(constant);
                        } else {
                          onFunctionSelected(constant);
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
}

class _ScientificFunctionButton extends StatelessWidget {
  const _ScientificFunctionButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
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
}
