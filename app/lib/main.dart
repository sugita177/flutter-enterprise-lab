import 'package:material_ui/material_ui.dart';
import 'screens/lifecycle_demo_screen.dart';

void main() {
  runApp(const EnterpriseLabApp());
}

class EnterpriseLabApp extends StatelessWidget {
  const EnterpriseLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Enterprise Handy Lab',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.indigo),
      ),
      home: const LifecycleDemoScreen(terminalId: 'HT-001'),
    );
  }
}
