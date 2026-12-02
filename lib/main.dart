import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const TorotoroApp());
}

/// Root widget: sets up the app title, the TORO TORO theme and the home screen.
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