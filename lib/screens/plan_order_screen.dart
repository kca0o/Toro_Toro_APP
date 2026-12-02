import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../data/food_item_dao.dart';
import '../data/order_plan_dao.dart';
import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../models/order_plan_item.dart';
import '../theme/app_theme.dart';
import '../utils/budget.dart';
import '../utils/dates.dart';
import '../utils/money.dart';
import '../widgets/budget_summary_bar.dart';

class PlanOrderScreen extends StatefulWidget {
  const PlanOrderScreen({super.key, this.foodItemDao, this.orderPlanDao});

  final FoodItemDao? foodItemDao;
  final OrderPlanDao? orderPlanDao;

  @override
  State<PlanOrderScreen> createState() => _PlanOrderScreenState();
}

class _PlanOrderScreenState extends State<PlanOrderScreen> {
  late final FoodItemDao _foodItemDao = widget.foodItemDao ?? FoodItemDao();
  late final OrderPlanDao _orderPlanDao = widget.orderPlanDao ?? OrderPlanDao();

  final TextEditingController _targetController = TextEditingController();
  DateTime? _selectedDate;
  final Set<int> _selectedIds = {};
  List<FoodItem> _menu = [];
  bool _loading = true;
  String? _loadError;

  // Stops Save from being pressed twice.
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Rebuild on each keystroke so the budget bar and locks stay current.
    _targetController.addListener(() => setState(() {}));
    _loadMenu();
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _loadMenu() async {
    try {
      final menu = await _foodItemDao.getAll();
      if (!mounted) return;
      setState(() {
        _menu = menu;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = '$e';
        _loading = false;
      });
    }
  }

  int? get _targetCents {
    final cents = parseDollarsToCents(_targetController.text);
    return (cents == null || cents <= 0) ? null : cents;
  }

  int get _totalCents => _menu
      .where((item) => _selectedIds.contains(item.id))
      .fold(0, (sum, item) => sum + item.costCents);

  bool get _overTarget {
    final target = _targetCents;
    return target != null && _totalCents > target;
  }

  bool get _canSave =>
      !_saving &&
      _targetCents != null &&
      _selectedDate != null &&
      _selectedIds.isNotEmpty &&
      !_overTarget;

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Selected items always deselect; new items are added only if they fit.
  void _onItemTap(FoodItem item) {
    final target = _targetCents;
    if (target == null) {
      _showSnackBar('Enter a target cost first');
      return;
    }
    if (_selectedIds.contains(item.id)) {
      setState(() => _selectedIds.remove(item.id));
      return;
    }
    if (fitsBudget(_totalCents, item.costCents, target)) {
      setState(() => _selectedIds.add(item.id!));
    } else {
      final over = overBy(_totalCents, item.costCents, target);
      _showSnackBar('Adding ${item.name} (${formatCents(item.costCents)}) '
          'would exceed your target by ${formatCents(over)}');
    }
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 2),
      helpText: 'Order date',
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    final date = _selectedDate!;
    final plan = OrderPlan(
      date: date,
      targetCostCents: _targetCents!,
      items: [
        for (final item in _menu)
          if (_selectedIds.contains(item.id)) OrderPlanItem.fromFoodItem(item),
      ],
      createdAt: DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      await _orderPlanDao.insert(plan);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _selectedIds.clear();
        _selectedDate = null;
      });
      _showSnackBar('Order plan saved for ${toDisplayDate(date)}: '
          '${plan.items.length} items, ${formatCents(plan.totalCents)} '
          'of ${formatCents(plan.targetCostCents)}');
    } on DatabaseException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      // plan_date is UNIQUE, so a second plan for the same day ends up here.
      if (e.isUniqueConstraintError()) {
        await _showDateTakenDialog(date);
      } else {
        _showSnackBar('Could not save the plan: $e');
      }
    }
  }

  Future<void> _showDateTakenDialog(DateTime date) async {
    final pickAnother = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Date already planned'),
        content: Text('A plan already exists for ${toDisplayDate(date)}. '
            'Each day can have only one plan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Pick another date'),
          ),
        ],
      ),
    );
    if (pickAnother == true && mounted) await _pickDate();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Could not load the menu.\n$_loadError',
              textAlign: TextAlign.center),
        ),
      );
    }

    final target = _targetCents;
    return Column(
      children: [
        _buildInputs(),
        if (target == null) _buildNotice('Enter a target cost first', kCopper),
        if (_overTarget)
          _buildNotice(
            'Your selection is ${formatCents(_totalCents - target!)} over the '
            'target. Remove items or raise the target to save.',
            Theme.of(context).colorScheme.error,
          ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: _menu.length,
            itemBuilder: (context, index) => _buildItemRow(_menu[index], target),
          ),
        ),
        BudgetSummaryBar(
          totalCents: _totalCents,
          targetCents: target,
          onSave: _canSave ? _save : null,
        ),
      ],
    );
  }

  Widget _buildInputs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: _targetController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                labelText: 'Target / day',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final cents = parseDollarsToCents(value ?? '');
                if (cents == null) return 'Enter an amount like 40 or 40.50';
                if (cents <= 0) return 'Must be more than \$0';
                return null;
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 56,
              child: OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(
                  _selectedDate == null
                      ? 'Pick a date'
                      : toDisplayDate(_selectedDate!),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotice(String text, Color color) {
    return Container(
      width: double.infinity,
      color: color.withValues(alpha: 0.15),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(text, style: TextStyle(color: color, fontSize: 13)),
    );
  }

  Widget _buildItemRow(FoodItem item, int? target) {
    final selected = _selectedIds.contains(item.id);
    // Greyed out when locked, or when adding it would go over the target.
    final available = target != null &&
        (selected || fitsBudget(_totalCents, item.costCents, target));
    final textColor = available ? kCream : kCream.withValues(alpha: 0.35);

    return ListTile(
      dense: true,
      onTap: () => _onItemTap(item),
      leading: Checkbox(
        value: selected,
        onChanged: (_) => _onItemTap(item),
      ),
      title: Text(
        item.name.toUpperCase(),
        style: TextStyle(color: textColor, letterSpacing: 0.5),
      ),
      subtitle: Text(
        item.category,
        style: TextStyle(color: textColor.withValues(alpha: 0.6), fontSize: 11),
      ),
      trailing: Text(
        formatCents(item.costCents),
        style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}
