import 'package:flutter/material.dart';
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

    return FlundsCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Saldo kas', style: text.bodySmall),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(formatRupiah(balance), style: text.displaySmall?.copyWith(fontSize: 28)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Flow(
                  label: 'Masuk bulan ini',
                  value: formatRupiahCompact(income),
                  color: pal.income,
                  icon: Icons.south_west_rounded,
                ),
              ),
              Container(width: 1, height: 34, color: pal.line),
              const SizedBox(width: 14),
              Expanded(
                child: _Flow(
                  label: 'Keluar bulan ini',
                  value: formatRupiahCompact(expense),
                  color: pal.expense,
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
  final IconData icon;

  const _Flow({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, style: text.titleMedium?.copyWith(color: color)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
