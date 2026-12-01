import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/debt_item.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/navigation.dart';
import '../widgets/debt_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/flunds_card.dart';
import 'debt_form_screen.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<DebtItem> _filterFor(int tabIndex, List<DebtItem> all) {
    if (tabIndex == 1) return all.where((d) => d.isReceivable).toList();
    if (tabIndex == 2) return all.where((d) => !d.isReceivable).toList();
    return all;
  }

  void _togglePaid(DebtItem debt) {
    final markPaid = !debt.isPaid;
    appData.toggleDebtPaid(debt.id);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(markPaid ? 'Ditandai lunas: ${debt.partyName}' : 'Status lunas dibatalkan'),
          action: SnackBarAction(label: 'Urungkan', onPressed: () => appData.toggleDebtPaid(debt.id)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Utang dan piutang'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Semua'),
            Tab(text: 'Piutang'),
            Tab(text: 'Utang'),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: appData,
        builder: (context, _) {
          final all = appData.debts;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: _TotalCard(
                            label: 'Piutang',
                            hint: 'Belum diterima',
                            value: formatRupiahCompact(appData.totalReceivable),
                            color: context.pal.income,
                            icon: Icons.call_received_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _TotalCard(
                            label: 'Utang',
                            hint: 'Belum dibayar',
                            value: formatRupiahCompact(appData.totalPayable),
                            color: context.pal.expense,
                            icon: Icons.call_made_rounded,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: List.generate(3, (i) {
                        final items = _filterFor(i, all);
                        if (items.isEmpty) {
                          return const EmptyState(
                            icon: Icons.handshake_outlined,
                            title: 'Belum ada catatan',
                            message: 'Tekan Catat untuk menambah utang atau piutang pertamamu.',
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final debt = items[index];
                            return DebtTile(
                              debt: debt,
                              onTap: () => pushScreen(context, DebtFormScreen(existing: debt)),
                              onTogglePaid: () => _togglePaid(debt),
                            );
                          },
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  final String label;
  final String hint;
  final String value;
  final Color color;
  final IconData icon;

  const _TotalCard({
    required this.label,
    required this.hint,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return FlundsCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 6),
              Text(label, style: text.bodySmall),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: text.titleLarge?.copyWith(color: color)),
          ),
          Text(hint, style: text.bodySmall),
        ],
      ),
    );
  }
}
