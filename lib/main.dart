import 'package:material_ui/material_ui.dart';

import 'screens/calculator_page.dart';

export 'models/calculation_entry.dart';
export 'screens/calculator_page.dart';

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
