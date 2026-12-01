import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/insight.dart';
import '../theme/app_theme.dart';
import '../utils/navigation.dart';
import '../widgets/flunds_card.dart';
import '../widgets/nav_destinations.dart';
import 'categories_list_screen.dart';
import 'savings_goals_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  void _handleTap(BuildContext context, Insight insight) {
    switch (insight.action) {
      case InsightAction.openDebts:
        goToTab(context, tabDebts);
      case InsightAction.openAnalysis:
        goToTab(context, tabAnalysis);
      case InsightAction.openGoals:
        pushScreen(context, const SavingsGoalsScreen());
      case InsightAction.openCategories:
        pushScreen(context, const CategoriesListScreen());
      case InsightAction.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    Color levelColor(InsightLevel level) => switch (level) {
          InsightLevel.critical => pal.expense,
          InsightLevel.warning => pal.warning,
          InsightLevel.info => pal.primary,
        };

    Color levelBg(InsightLevel level) => switch (level) {
          InsightLevel.critical => pal.expenseSoft,
          InsightLevel.warning => pal.warningSoft,
          InsightLevel.info => pal.primarySoft,
        };

    return Scaffold(
      appBar: AppBar(title: const Text('Pemberitahuan')),
      body: ListenableBuilder(
        listenable: appData,
        builder: (context, _) {
          final insights = appData.insights;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                itemCount: insights.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final insight = insights[i];
                  final tappable = insight.action != InsightAction.none;

                  return FlundsCard(
                    radius: 16,
                    padding: const EdgeInsets.all(14),
                    onTap: tappable ? () => _handleTap(context, insight) : null,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: levelBg(insight.level),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(insight.icon, size: 19, color: levelColor(insight.level)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(insight.title, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(insight.message, style: text.bodySmall),
                            ],
                          ),
                        ),
                        if (tappable)
                          Padding(
                            padding: const EdgeInsets.only(left: 6, top: 8),
                            child: Icon(Icons.chevron_right, size: 18, color: pal.muted),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
