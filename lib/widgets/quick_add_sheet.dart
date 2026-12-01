import 'package:flutter/material.dart';
import '../models/category.dart';
import '../screens/debt_form_screen.dart';
import '../screens/goal_form_screen.dart';
import '../screens/owner_withdraw_screen.dart';
import '../screens/transaction_form_screen.dart';
import '../theme/app_theme.dart';

Future<void> showQuickAddSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final pal = sheetContext.pal;
      final text = Theme.of(sheetContext).textTheme;

      void open(Widget screen) {
        final navigator = Navigator.of(sheetContext);
        navigator.pop();
        navigator.push(MaterialPageRoute<void>(builder: (_) => screen));
      }

      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Text('Catat apa?', style: text.titleLarge),
              ),
              _Action(
                icon: Icons.south_west_rounded,
                color: pal.income,
                title: 'Uang masuk',
                subtitle: 'Penjualan atau setoran',
                onTap: () => open(const TransactionFormScreen(initialType: CategoryType.income)),
              ),
              _Action(
                icon: Icons.north_east_rounded,
                color: pal.expense,
                title: 'Uang keluar',
                subtitle: 'Belanja stok atau biaya',
                onTap: () => open(const TransactionFormScreen(initialType: CategoryType.expense)),
              ),
              _Action(
                icon: Icons.call_received_rounded,
                color: pal.income,
                title: 'Piutang baru',
                subtitle: 'Pelanggan yang belum membayar',
                onTap: () => open(const DebtFormScreen(initialIsReceivable: true)),
              ),
              _Action(
                icon: Icons.call_made_rounded,
                color: pal.expense,
                title: 'Utang baru',
                subtitle: 'Tagihan yang belum kamu bayar',
                onTap: () => open(const DebtFormScreen(initialIsReceivable: false)),
              ),
              _Action(
                icon: Icons.savings_outlined,
                color: pal.info,
                title: 'Ambil gaji pemilik',
                subtitle: 'Tarik dari kas usaha',
                onTap: () => open(const OwnerWithdrawScreen()),
              ),
              _Action(
                icon: Icons.flag_outlined,
                color: pal.primary,
                title: 'Target menabung',
                subtitle: 'Alat baru atau dana darurat',
                onTap: () => open(const GoalFormScreen()),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Action extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _Action({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.16), shape: BoxShape.circle),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: Icon(Icons.chevron_right, color: context.pal.muted),
    );
  }
}
