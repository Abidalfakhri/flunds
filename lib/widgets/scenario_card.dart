import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'flunds_card.dart';

class ScenarioCard extends StatelessWidget {
  final String label;
  final int runwayBefore;
  final int runwayAfter;

  const ScenarioCard({super.key, required this.label, required this.runwayBefore, required this.runwayAfter});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final delta = runwayAfter - runwayBefore;
    final deltaColor = delta < 0 ? pal.expense : pal.income;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FlundsCard(
        radius: 16,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sebelum', style: text.bodySmall),
                      Text('$runwayBefore hari', style: text.titleMedium),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward, size: 16, color: pal.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sesudah', style: text.bodySmall),
                      Text('$runwayAfter hari', style: text.titleMedium),
                    ],
                  ),
                ),
                Text(
                  '${delta > 0 ? '+' : ''}$delta hari',
                  style: TextStyle(color: deltaColor, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
