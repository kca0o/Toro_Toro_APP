import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'history_screen.dart';
import 'menu_screen.dart';
import 'plan_order_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  bool _editingMenu = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo.png', height: 48),
            const SizedBox(width: 12),
            const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'T O R O  T O R O',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'SUSHI + POKE',
                  style: TextStyle(fontSize: 11, letterSpacing: 3, color: kCopper),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              tooltip: _editingMenu ? 'Done editing' : 'Edit menu',
              icon: Icon(_editingMenu ? Icons.check : Icons.edit),
              color: _editingMenu ? kCopper : null,
              onPressed: () => setState(() => _editingMenu = !_editingMenu),
            ),
        ],
      ),
      // Each tab is rebuilt when opened, so History picks up newly saved plans.
      body: switch (_selectedIndex) {
        0 => MenuScreen(editing: _editingMenu),
        1 => const PlanOrderScreen(),
        _ => const HistoryScreen(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        // Leaving the Menu tab turns editing off.
        onDestinationSelected: (index) => setState(() {
          _selectedIndex = index;
          _editingMenu = false;
        }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
          NavigationDestination(icon: Icon(Icons.add_shopping_cart), label: 'Plan'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Orders'),
        ],
      ),
    );
  }
}
