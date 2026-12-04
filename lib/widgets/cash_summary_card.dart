import 'package:flutter/material.dart';
import '../data/app_settings.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'flunds_card.dart';

class CashSummaryCard extends StatelessWidget {
  final int balance;
  final int income;
  final int expense;
  final VoidCallback? onTap;

  const CashSummaryCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) => _card(context, pal, text, appSettings.hideBalance),
    );
  }

  Widget _card(BuildContext context, FlundsPalette pal, TextTheme text, bool hide) {
    const masked = 'Rp ••••••';

    return FlundsCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: pal.primarySoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(Icons.account_balance_wallet_outlined, size: 16, color: pal.primary),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text('Saldo kas', style: text.bodySmall)),
              IconButton(
                tooltip: hide ? 'Tampilkan saldo' : 'Sembunyikan saldo',
                visualDensity: VisualDensity.compact,
                onPressed: () => appSettings.setHideBalance(!hide),
                icon: Icon(
                  hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: pal.muted,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              hide ? masked : formatRupiah(balance),
              style: text.displaySmall?.copyWith(fontSize: 30),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Flow(
                  label: 'Masuk bulan ini',
                  value: hide ? masked : formatRupiahCompact(income),
                  color: pal.income,
                  background: pal.incomeSoft,
                  icon: Icons.south_west_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Flow(
                  label: 'Keluar bulan ini',
                  value: hide ? masked : formatRupiahCompact(expense),
                  color: pal.expense,
                  background: pal.expenseSoft,
                  icon: Icons.north_east_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Flow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color background;
  final IconData icon;

  const _Flow({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: text.bodySmall?.copyWith(color: color),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value, style: text.titleMedium?.copyWith(color: color)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
