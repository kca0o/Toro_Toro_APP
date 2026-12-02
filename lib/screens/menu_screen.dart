import 'package:material_ui/material_ui.dart';

import '../data/food_item_dao.dart';
import '../models/food_item.dart';
import '../theme/app_theme.dart';
import '../utils/money.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/food_item_form_dialog.dart';

// Feature 1 shows the menu grouped by category.
// Feature 5 adds items (FAB), edits them (tap) and deletes them (swipe left),
// but only while [editing] is on. Otherwise the menu is read-only.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, this.editing = false});

  final bool editing;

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

  // Reloads from the database. FutureBuilder keeps showing the old list
  void _reload() {
    setState(() => _menuFuture = _dao.getAll());
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Opens the form dialog. Pass [existing] to edit, or leave it null to add.
  Future<void> _openForm(List<FoodItem> items, {FoodItem? existing}) async {
    final categories = <String>{for (final item in items) item.category}.toList();
    final saved = await showDialog<FoodItem>(
      context: context,
      builder: (_) => FoodItemFormDialog(
        dao: _dao,
        categories: categories,
        existing: existing,
      ),
    );
    if (saved == null || !mounted) return;
    _reload();
    _showSnackBar(existing == null ? 'Added ${saved.name}' : 'Updated ${saved.name}');
  }

  Future<bool> _confirmDelete(FoodItem item) {
    return showConfirmDialog(
      context,
      title: 'Delete ${item.name}?',
      message: 'It will be removed from the menu. '
          'Saved order plans keep their own copy of its name and price.',
    );
  }

  // Called after the swipe is confirmed. The row must leave the list right
  // away, so it is removed from the loaded list before the database call.
  Future<void> _delete(List<FoodItem> items, FoodItem item) async {
    setState(() => items.remove(item));
    try {
      await _dao.delete(item.id!);
      if (!mounted) return;
      _showSnackBar('Deleted ${item.name}');
    } catch (e) {
      if (!mounted) return;
      _reload();
      _showSnackBar('Could not delete ${item.name}: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FoodItem>>(
      future: _menuFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData && !snapshot.hasError) {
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
        final items = snapshot.data!;
        final editing = widget.editing;
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: editing
              ? FloatingActionButton(
                  tooltip: 'Add item',
                  onPressed: () => _openForm(items),
                  child: const Icon(Icons.add),
                )
              : null,
          body: Column(
            children: [
              if (editing)
                Container(
                  width: double.infinity,
                  color: kCopper.withValues(alpha: 0.15),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: const Text(
                    'Editing menu: tap an item to edit, swipe left to delete',
                    style: TextStyle(color: kCopper, fontSize: 12),
                  ),
                ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(editing
                            ? 'The menu is empty. Tap + to add an item.'
                            : 'The menu is empty.'),
                      )
                    : ListView(
                        padding: const EdgeInsets.only(bottom: 88),
                        children: _buildRows(items),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  //Items arrive sorted by category, so a header is added whenever the

  List<Widget> _buildRows(List<FoodItem> items) {
    final rows = <Widget>[];
    String? currentCategory;
    for (final item in items) {
      if (item.category != currentCategory) {
        currentCategory = item.category;
        rows.add(_CategoryHeader(currentCategory));
      }
      rows.add(
        Dismissible(
          key: ValueKey(item.id),
          direction: widget.editing
              ? DismissDirection.endToStart
              : DismissDirection.none,
          background: Container(
            color: Theme.of(context).colorScheme.error,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Icon(Icons.delete, color: Theme.of(context).colorScheme.onError),
          ),
          confirmDismiss: (_) => _confirmDelete(item),
          onDismissed: (_) => _delete(items, item),
          child: _MenuRow(
            item,
            onTap: widget.editing ? () => _openForm(items, existing: item) : null,
          ),
        ),
      );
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
  const _MenuRow(this.item, {this.onTap});

  final FoodItem item;

  /// Null while the menu is read-only, so the row isn't tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      onTap: onTap,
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
