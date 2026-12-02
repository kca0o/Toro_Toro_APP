import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'menu_screen.dart';
import 'plan_order_screen.dart';

// Top-level scaffold with the bottom NavigationBar: Menu, Plan and Orders.

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  //The menu is read-only until the pencil in the AppBar turns this on.
  bool _editingMenu = false;

  static const List<String> _titles = ['Menu', 'Plan Your Order', 'Order Plans'];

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
      body: switch (_selectedIndex) {
        0 => MenuScreen(editing: _editingMenu),
        1 => const PlanOrderScreen(),
        _ => Center(
            child: Text(
              '${_titles[_selectedIndex]} coming soon',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        // Leaving the Menu tab always switches editing back off.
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
