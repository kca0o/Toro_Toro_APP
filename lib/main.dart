import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const TorotoroApp());
}

class TorotoroApp extends StatelessWidget {
  const TorotoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TORO TORO',
      debugShowCheckedModeBanner: false,
      theme: toroTheme,
      home: const HomeShell(),
    );
  }
}