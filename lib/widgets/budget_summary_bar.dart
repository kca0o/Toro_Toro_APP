import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/money.dart';

/// Sticky footer on the Plan screen: running total against the target,
/// a progress bar that turns from copper to red near the limit, and Save.
class BudgetSummaryBar extends StatelessWidget {
  const BudgetSummaryBar({
    super.key,
    required this.totalCents,
    required this.targetCents,
    required this.onSave,
    this.saveLabel = 'SAVE ORDER PLAN',
  });

  final int totalCents;

  /// Null while the target field is empty or invalid.
  final int? targetCents;

  /// Null disables the Save button.
  final VoidCallback? onSave;
  final String saveLabel;

  @override
  Widget build(BuildContext context) {
    final target = targetCents;
    final errorColor = Theme.of(context).colorScheme.error;

    final String summary;
    double progress = 0;
    Color barColor = kCopper;
    if (target == null) {
      summary = '${formatCents(totalCents)} selected · enter a target';
    } else {
      final left = target - totalCents;
      summary = left >= 0
          ? '${formatCents(totalCents)} of ${formatCents(target)} · ${formatCents(left)} left'
          : '${formatCents(totalCents)} of ${formatCents(target)} · ${formatCents(-left)} over';
      progress = (totalCents / target).clamp(0.0, 1.0);
      // Copper until 75% of the target, then blends to red at 100%.
      final danger = ((progress - 0.75) / 0.25).clamp(0.0, 1.0);
      barColor = left < 0 ? errorColor : Color.lerp(kCopper, errorColor, danger)!;
    }

    return Material(
      color: kCharcoalLight,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                summary,
                style: const TextStyle(color: kCream, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  color: barColor,
                  backgroundColor: kCream.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onSave,
                child: Text(saveLabel, style: const TextStyle(letterSpacing: 1.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
