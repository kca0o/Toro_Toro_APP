import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../data/food_item_dao.dart';
import '../models/food_item.dart';
import '../utils/money.dart';

/// Add / Edit dialog for one menu item. It saves through [dao] itself so a
/// duplicate name can be shown as an inline error on the Name field.
/// Pops with the saved [FoodItem], or null if the user cancels.
class FoodItemFormDialog extends StatefulWidget {
  const FoodItemFormDialog({
    super.key,
    required this.dao,
    required this.categories,
    this.existing,
  });

  final FoodItemDao dao;
  final List<String> categories;

  /// The item being edited, or null when adding a new one.
  final FoodItem? existing;

  @override
  State<FoodItemFormDialog> createState() => _FoodItemFormDialogState();
}

class _FoodItemFormDialogState extends State<FoodItemFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  String? _category;

  /// Set when the database rejects the name as a duplicate.
  String? _nameError;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _nameController = TextEditingController(text: item?.name ?? '');
    _priceController = TextEditingController(
      text: item == null ? '' : (item.costCents / 100).toStringAsFixed(2),
    );
    _category = item?.category;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  List<String> get _categoryOptions {
    final options = [...widget.categories];
    if (_category != null && !options.contains(_category)) {
      options.add(_category!);
    }
    return options;
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter a name';
    return null;
  }

  String? _validatePrice(String? value) {
    final cents = parseDollarsToCents(value ?? '');
    if (cents == null) return 'Enter a price like 12 or 12.50';
    if (cents <= 0) return 'Price must be more than \$0';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final item = FoodItem(
      id: widget.existing?.id,
      name: _nameController.text.trim(),
      costCents: parseDollarsToCents(_priceController.text)!,
      category: _category!,
    );

    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await widget.dao.update(item);
        if (!mounted) return;
        Navigator.of(context).pop(item);
      } else {
        final id = await widget.dao.insert(item);
        if (!mounted) return;
        Navigator.of(context).pop(item.copyWith(id: id));
      }
    } on DatabaseException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _nameError = e.isUniqueConstraintError()
            ? 'An item named "${item.name}" already exists'
            : 'Could not save: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? 'Edit Menu Item' : 'Add Menu Item'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: !_isEdit,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: _validateName,
                forceErrorText: _nameError,
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Price',
                  prefixText: '\$ ',
                ),
                validator: _validatePrice,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final category in _categoryOptions)
                    DropdownMenuItem(value: category, child: Text(category)),
                ],
                onChanged: (value) => setState(() => _category = value),
                validator: (value) => value == null ? 'Pick a category' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
