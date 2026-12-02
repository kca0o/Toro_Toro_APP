import 'package:material_ui/material_ui.dart';

import '../data/food_item_dao.dart';
import '../models/food_item.dart';
import '../theme/app_theme.dart';
import '../utils/money.dart';

/// Feature 1: shows the whole menu from SQLite, grouped by category.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final FoodItemDao _dao = FoodItemDao();
  late Future<List<FoodItem>> _menuFuture;

  @override
  void initState() {
    super.initState();
    _menuFuture = _dao.getAll();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FoodItem>>(
      future: _menuFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Could not load the menu.\n${snapshot.error}',
                  textAlign: TextAlign.center),
            ),
          );
        }
        final items = snapshot.data ?? const <FoodItem>[];
        if (items.isEmpty) {
          return const Center(child: Text('The menu is empty.'));
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: _buildRows(items),
        );
      },
    );
  }

  /// Items arrive sorted by category, so a header is added whenever the
  /// category changes.
  List<Widget> _buildRows(List<FoodItem> items) {
    final rows = <Widget>[];
    String? currentCategory;
    for (final item in items) {
      if (item.category != currentCategory) {
        currentCategory = item.category;
        rows.add(_CategoryHeader(currentCategory));
      }
      rows.add(_MenuRow(item));
    }
    return rows;
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader(this.category);

  final String category;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Row(
        children: [
          Text(
            category.toUpperCase(),
            style: const TextStyle(
              color: kCopper,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Divider(color: kCopper, thickness: 1)),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.item);

  final FoodItem item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(
        item.name.toUpperCase(),
        style: const TextStyle(color: kCream, letterSpacing: 0.5),
      ),
      trailing: Text(
        formatCents(item.costCents),
        style: const TextStyle(color: kCream, fontWeight: FontWeight.w600),
      ),
    );
  }
}
