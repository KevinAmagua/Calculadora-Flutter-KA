import 'package:material_ui/material_ui.dart';

import '../models/calculation_entry.dart';

class CalculationHistorySheet {
  static void show({
    required BuildContext context,
    required List<CalculationEntry> entries,
    required String Function(double) formatNumber,
    required VoidCallback onClear,
    required ValueChanged<CalculationEntry> onEntrySelected,
  }) {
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
                    if (entries.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          onClear();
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
                child: entries.isEmpty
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
                        itemCount: entries.length,
                        separatorBuilder: (_, _) => Divider(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                        itemBuilder: (context, index) {
                          final entry = entries[index];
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
                                formatNumber(entry.result),
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  color: Color(0xFF67E8C0),
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onTap: () {
                                onEntrySelected(entry);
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
}
