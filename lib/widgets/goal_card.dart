import 'package:flutter/material.dart';
import '../models/savings_goal.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'flunds_card.dart';

class GoalCard extends StatelessWidget {
  final SavingsGoal goal;
  final VoidCallback? onTap;
  final VoidCallback? onContribute;
  final double? width;

  const GoalCard({
    super.key,
    required this.goal,
    this.onTap,
    this.onContribute,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final tone = pal.tone(goal.color);
    final daysLeft = goal.daysLeft;
    final deadlineLabel = goal.isComplete
        ? 'Target tercapai'
        : (daysLeft < 0 ? 'Lewat tenggat' : '$daysLeft hari lagi');

    return SizedBox(
      width: width,
      child: FlundsCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(goal.icon, color: tone, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    goal.name,
                    style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: goal.progress,
                minHeight: 8,
                backgroundColor: pal.line,
                valueColor: AlwaysStoppedAnimation<Color>(tone),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${formatRupiahCompact(goal.currentAmount)} dari ${formatRupiahCompact(goal.targetAmount)}',
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(deadlineLabel, style: text.bodySmall),
            if (onContribute != null) ...[
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: onContribute,
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40), padding: EdgeInsets.zero),
                child: const Text('Tambah tabungan', style: TextStyle(fontSize: 12.5)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
