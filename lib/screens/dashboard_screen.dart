import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/insight.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/navigation.dart';
import '../utils/responsive.dart';
import '../widgets/ai_insight_card.dart';
import '../widgets/cash_summary_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/flunds_card.dart';
import '../widgets/goal_card.dart';
import '../widgets/greeting_header.dart';
import '../widgets/nav_destinations.dart';
import '../widgets/owner_cut_card.dart';
import '../widgets/runway_card.dart';
import '../widgets/section_header.dart';
import '../widgets/transaction_tile.dart';
import 'ai_assistant_screen.dart';
import 'business_settings_screen.dart';
import 'categories_list_screen.dart';
import 'goal_form_screen.dart';
import 'notifications_screen.dart';
import 'owner_withdraw_screen.dart';
import 'savings_goals_screen.dart';
import 'simulation_screen.dart';
import 'transaction_detail_screen.dart';

List<Widget> _spaced(List<Widget> items, [double gap = 14]) => [
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0) SizedBox(height: gap),
        items[i],
      ],
    ];

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: appData,
          builder: (context, _) {
            final insights = appData.insights;
            final alertCount = insights.where((i) => i.level != InsightLevel.info).length;
            final topInsight = insights.reduce((a, b) => b.level.index > a.level.index ? b : a);
            final hasDebts = appData.totalReceivable > 0 || appData.totalPayable > 0;
            final sidePadding = context.isExpanded ? 32.0 : 18.0;
            final twoColumns = context.screenWidth >= 900;

            final runway = RunwayCard(
              runwayDays: appData.runwayDays,
              thresholdDays: appData.runwayThresholdDays,
              progress: appData.runwayProgress,
              statusLabel: appData.runwayStatusLabel,
              onEditThreshold: () => pushScreen(context, const BusinessSettingsScreen()),
            );
            final cash = CashSummaryCard(
              balance: appData.currentBalance,
              income: appData.monthIncome,
              expense: appData.monthExpense,
              onTap: () => goToTab(context, tabAnalysis),
            );
            final owner = OwnerCutCard(
              safeAmount: appData.ownerCutSafeAmount,
              onWithdrawPressed: () => pushScreen(context, const OwnerWithdrawScreen()),
            );
            const debts = _DebtSummary();
            const tools = _Shortcuts();
            const ai = AiInsightCard();
            const goals = _GoalsSection();
            const recent = _RecentSection();

            final header = GreetingHeader(
              userName: appData.ownerName.split(' ').first,
              businessName: appData.businessName,
              notificationCount: alertCount,
              onNotificationTap: () => pushScreen(context, const NotificationsScreen()),
              onAvatarTap: () => goToTab(context, tabAccount),
            );

            final banner = topInsight.level == InsightLevel.info
                ? null
                : _AlertBanner(
                    insight: topInsight,
                    onTap: () => pushScreen(context, const NotificationsScreen()),
                  );

            final Widget content = twoColumns
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: Column(children: _spaced([runway, cash, owner, if (hasDebts) debts, recent]))),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: Column(children: _spaced([tools, ai, goals]))),
                    ],
                  )
                : Column(children: _spaced([runway, cash, tools, owner, if (hasDebts) debts, ai, goals, recent]));

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(sidePadding, 14, sidePadding, 96),
              child: ContentBounds(
                maxWidth: context.isExpanded ? 980 : 720,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _spaced([header, if (banner != null) banner, content], 16),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AlertBanner extends StatelessWidget {
  final Insight insight;
  final VoidCallback onTap;

  const _AlertBanner({required this.insight, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final critical = insight.level == InsightLevel.critical;
    final color = critical ? pal.expense : pal.warning;

    return FlundsCard(
      onTap: onTap,
      radius: 16,
      padding: const EdgeInsets.all(14),
      color: critical ? pal.expenseSoft : pal.warningSoft,
      borderColor: Colors.transparent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(insight.icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insight.title, style: text.titleSmall?.copyWith(color: color, fontSize: 13.5)),
                const SizedBox(height: 3),
                Text(insight.message, style: text.bodySmall?.copyWith(color: color)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: color, size: 20),
        ],
      ),
    );
  }
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Row(
      children: [
        Expanded(
          child: _ShortcutTile(
            icon: Icons.auto_awesome,
            label: 'Tanya AI',
            color: pal.primary,
            soft: pal.primarySoft,
            onTap: () => pushScreen(context, const AiAssistantScreen()),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ShortcutTile(
            icon: Icons.science_outlined,
            label: 'Simulasi',
            color: pal.info,
            soft: pal.infoSoft,
            onTap: () => pushScreen(context, const SimulationScreen()),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ShortcutTile(
            icon: Icons.flag_outlined,
            label: 'Target',
            color: pal.accent,
            soft: pal.accentSoft,
            onTap: () => pushScreen(context, const SavingsGoalsScreen()),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ShortcutTile(
            icon: Icons.category_outlined,
            label: 'Kategori',
            color: pal.warning,
            soft: pal.warningSoft,
            onTap: () => pushScreen(context, const CategoriesListScreen()),
          ),
        ),
      ],
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color soft;
  final VoidCallback onTap;

  const _ShortcutTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.soft,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FlundsCard(
      radius: 18,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _DebtSummary extends StatelessWidget {
  const _DebtSummary();

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final receivable = appData.totalReceivable;
    final payable = appData.totalPayable;
    if (receivable == 0 && payable == 0) return const SizedBox.shrink();

    return FlundsCard(
      onTap: () => goToTab(context, tabDebts),
      child: Row(
        children: [
          Expanded(
            child: _DebtSide(
              label: 'Piutang',
              hint: 'Belum diterima',
              value: receivable,
              color: pal.income,
              icon: Icons.call_received_rounded,
            ),
          ),
          Container(width: 1, height: 38, color: pal.line),
          const SizedBox(width: 14),
          Expanded(
            child: _DebtSide(
              label: 'Utang',
              hint: 'Belum dibayar',
              value: payable,
              color: pal.expense,
              icon: Icons.call_made_rounded,
            ),
          ),
          Icon(Icons.chevron_right, color: pal.muted),
        ],
      ),
    );
  }
}

class _DebtSide extends StatelessWidget {
  final String label;
  final String hint;
  final int value;
  final Color color;
  final IconData icon;

  const _DebtSide({
    required this.label,
    required this.hint,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.bodySmall),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(formatRupiahCompact(value), style: text.titleMedium?.copyWith(color: color)),
              ),
              Text(hint, style: text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }
}

class _GoalsSection extends StatelessWidget {
  const _GoalsSection();

  @override
  Widget build(BuildContext context) {
    final goals = appData.goals;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Target menabung',
          actionLabel: 'Kelola',
          onActionTap: () => pushScreen(context, const SavingsGoalsScreen()),
        ),
        const SizedBox(height: 6),
        if (goals.isEmpty)
          FlundsCard(
            child: EmptyState(
              icon: Icons.flag_outlined,
              title: 'Belum ada target',
              message: 'Buat target untuk alat baru atau dana darurat usaha.',
              actionLabel: 'Buat target',
              onAction: () => pushScreen(context, const GoalFormScreen()),
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < goals.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    GoalCard(
                      goal: goals[i],
                      width: 224,
                      onTap: () => pushScreen(context, const SavingsGoalsScreen()),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _RecentSection extends StatelessWidget {
  const _RecentSection();

  @override
  Widget build(BuildContext context) {
    final recent = appData.recentTransactions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Transaksi terbaru',
          actionLabel: 'Lihat semua',
          onActionTap: () => goToTab(context, tabTransactions),
        ),
        const SizedBox(height: 6),
        FlundsCard(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: recent.isEmpty
              ? const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Belum ada transaksi',
                  message: 'Tekan Catat untuk mencatat uang masuk atau keluar pertamamu.',
                )
              : Column(
                  children: [
                    for (var i = 0; i < recent.length; i++)
                      TransactionTile(
                        item: recent[i],
                        showDivider: i < recent.length - 1,
                        onTap: () => pushScreen(context, TransactionDetailScreen(transactionId: recent[i].id)),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
