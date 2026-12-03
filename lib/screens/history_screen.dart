import 'package:material_ui/material_ui.dart';

import '../data/order_plan_dao.dart';
import '../models/order_plan.dart';
import '../models/order_plan_summary.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../utils/money.dart';
import '../widgets/confirm_dialog.dart';
import 'plan_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.orderPlanDao});

  final OrderPlanDao? orderPlanDao;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final OrderPlanDao _dao = widget.orderPlanDao ?? OrderPlanDao();

  late Future<List<OrderPlanSummary>> _summariesFuture;

  DateTime? _queryDate;
  Future<OrderPlan?>? _queryFuture;

  @override
  void initState() {
    super.initState();
    _summariesFuture = _dao.getAllSummaries();
  }

  void _reload() {
    setState(() {
      _summariesFuture = _dao.getAllSummaries();
      if (_queryDate != null) _queryFuture = _dao.getByDate(_queryDate!);
    });
  }

  Future<void> _pickQueryDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _queryDate ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 2),
      helpText: 'Find plan for',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _queryDate = picked;
      _queryFuture = _dao.getByDate(picked);
    });
  }

  void _clearQuery() {
    setState(() {
      _queryDate = null;
      _queryFuture = null;
    });
  }

  // Reloads on return in case the plan changed.
  Future<void> _openPlan(int planId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlanDetailScreen(planId: planId, orderPlanDao: _dao),
      ),
    );
    if (!mounted) return;
    _reload();
  }

  // Dismissible needs the row gone right away, so it is removed before the database call.
  Future<void> _deletePlan(List<OrderPlanSummary> plans, OrderPlanSummary plan) async {
    setState(() => plans.remove(plan));
    await _dao.delete(plan.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Deleted plan for ${toDisplayDate(plan.date)}')));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildQueryBar(),
        if (_queryFuture != null) _buildQueryResult(),
        const _SectionHeader('ALL PLANS'),
        Expanded(child: _buildAllPlans()),
      ],
    );
  }

  Widget _buildQueryBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          const Text('Find by date', style: TextStyle(color: kCream)),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _pickQueryDate,
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(
                _queryDate == null ? 'Pick' : toDisplayDate(_queryDate!),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (_queryDate != null)
            TextButton(onPressed: _clearQuery, child: const Text('Clear')),
        ],
      ),
    );
  }

  Widget _buildQueryResult() {
    return FutureBuilder<OrderPlan?>(
      future: _queryFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final plan = snapshot.data;
        if (plan == null) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(
              'No order plan found for ${toDisplayDate(_queryDate!)}',
              textAlign: TextAlign.center,
              style: TextStyle(color: kCream.withValues(alpha: 0.7)),
            ),
          );
        }
        return Card(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          color: kCharcoalLight,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: kCopper),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            onTap: () => _openPlan(plan.id!),
            leading: const Icon(Icons.check_circle, color: kCopper),
            title: Text(
              '${toDisplayDate(plan.date)} · ${itemCountLabel(plan.items.length)}',
              style: const TextStyle(color: kCream),
            ),
            subtitle: Text(
              '${formatCents(plan.totalCents)} / ${formatCents(plan.targetCostCents)}',
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }

  Widget _buildAllPlans() {
    return FutureBuilder<List<OrderPlanSummary>>(
      future: _summariesFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData && !snapshot.hasError) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Could not load plans.\n${snapshot.error}'));
        }
        final plans = snapshot.data!;
        if (plans.isEmpty) {
          return const Center(
            child: Text('No plans yet. Create one in the Plan tab.'),
          );
        }
        return ListView.separated(
          itemCount: plans.length,
          separatorBuilder: (_, _) => const Divider(height: 1, indent: 16, endIndent: 16),
          itemBuilder: (context, index) {
            final plan = plans[index];
            return Dismissible(
              key: ValueKey(plan.id),
              direction: DismissDirection.endToStart,
              background: Container(
                color: Theme.of(context).colorScheme.error,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Icon(Icons.delete, color: Theme.of(context).colorScheme.onError),
              ),
              confirmDismiss: (_) => showConfirmDialog(
                context,
                title: 'Delete this plan?',
                message: 'The plan for ${toDisplayDate(plan.date)} and its '
                    '${itemCountLabel(plan.itemCount)} will be removed.',
              ),
              onDismissed: (_) => _deletePlan(plans, plan),
              child: ListTile(
                onTap: () => _openPlan(plan.id),
                title: Text(toDisplayDate(plan.date), style: const TextStyle(color: kCream)),
                subtitle: Text(itemCountLabel(plan.itemCount)),
                trailing: Text(
                  formatCents(plan.totalCents),
                  style: const TextStyle(color: kCream, fontWeight: FontWeight.w600),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(color: kCopper, fontWeight: FontWeight.w600, letterSpacing: 2),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Divider(color: kCopper)),
        ],
      ),
    );
  }
}
