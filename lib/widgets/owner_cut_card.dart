import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'flunds_card.dart';
import 'info_sheet.dart';

class OwnerCutCard extends StatelessWidget {
  final int safeAmount;
  final VoidCallback? onWithdrawPressed;

  const OwnerCutCard({super.key, required this.safeAmount, this.onWithdrawPressed});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final amountText = safeAmount > 0 ? 'Aman diambil ${formatRupiahCompact(safeAmount)}' : 'Belum ada yang aman diambil';

    return FlundsCard(
      color: pal.infoSoft,
      borderColor: Colors.transparent,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: pal.surface, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.savings_outlined, color: pal.info, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Gaji pemilik', style: text.bodySmall?.copyWith(color: pal.info, fontWeight: FontWeight.w600)),
                    IconButton(
                      tooltip: 'Apa itu gaji pemilik?',
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      onPressed: () => showInfoSheet(
                        context,
                        icon: Icons.savings_outlined,
                        title: 'Apa itu gaji pemilik?',
                        body: 'Uang dari kas usaha yang aman kamu ambil untuk keperluan pribadi tanpa '
                            'mengganggu modal operasional. Flunds menghitungnya dari kelebihan saldo di atas '
                            'cadangan operasional, dikali porsi yang kamu atur di pengaturan usaha.',
                      ),
                      icon: Icon(Icons.help_outline, size: 16, color: pal.info),
                    ),
                  ],
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(amountText, style: text.titleMedium),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onWithdrawPressed,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 42),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text('Ambil'),
          ),
        ],
      ),
    );
  }
}
