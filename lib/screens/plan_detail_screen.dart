import 'package:material_ui/material_ui.dart';

import '../data/order_plan_dao.dart';
import '../models/order_plan.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../utils/money.dart';

class PlanDetailScreen extends StatefulWidget {
  const PlanDetailScreen({super.key, required this.planId, this.orderPlanDao});

  final int planId;

  final OrderPlanDao? orderPlanDao;

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  late final OrderPlanDao _dao = widget.orderPlanDao ?? OrderPlanDao();
  late Future<OrderPlan?> _planFuture;

  @override
  void initState() {
    super.initState();
    _planFuture = _dao.getById(widget.planId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Plan')),
      body: FutureBuilder<OrderPlan?>(
        future: _planFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Could not load the plan.\n${snapshot.error}'));
          }
          final plan = snapshot.data;
          if (plan == null) {
            return const Center(child: Text('This plan no longer exists.'));
          }
          return _buildPlan(plan);
        },
      ),
    );
  }

  Widget _buildPlan(OrderPlan plan) {
    final remaining = plan.remainingCents;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          toDisplayDate(plan.date),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: kCream),
        ),
        const SizedBox(height: 4),
        Text(
          'Target ${formatCents(plan.targetCostCents)} · ${itemCountLabel(plan.items.length)}',
          style: const TextStyle(color: kCopper, letterSpacing: 0.5),
        ),
        const SizedBox(height: 16),
        const Divider(color: kCopper),
        for (final item in plan.items)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              item.itemName.toUpperCase(),
              style: const TextStyle(color: kCream, letterSpacing: 0.5),
            ),
            // food_item_id is NULL once the menu item has been deleted.
            subtitle: item.foodItemId == null
                ? const Text('No longer on the menu', style: TextStyle(fontSize: 11))
                : null,
            trailing: Text(
              formatCents(item.costCents),
              style: const TextStyle(color: kCream, fontWeight: FontWeight.w600),
            ),
          ),
        const Divider(color: kCopper),
        _summaryRow('Total', formatCents(plan.totalCents), bold: true),
        _summaryRow(
          remaining >= 0 ? 'Remaining' : 'Over target',
          formatCents(remaining.abs()),
          color: remaining >= 0 ? kCopper : Theme.of(context).colorScheme.error,
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false, Color color = kCream}) {
    final style = TextStyle(
      color: color,
      fontSize: 16,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
