import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Top-level scaffold with the bottom NavigationBar: Menu, Plan and Orders.
/// The tab bodies are placeholders until each feature is built.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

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
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'T O R O  T O R O',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  _titles[_selectedIndex].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 3,
                    color: ToroColors.copper,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Center(
        child: Text(
          '${_titles[_selectedIndex]} coming soon',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
          NavigationDestination(icon: Icon(Icons.add_shopping_cart), label: 'Plan'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Orders'),
        ],
      ),
    );
  }
}
