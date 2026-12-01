import 'package:flutter/material.dart';
import '../models/debt_item.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'flunds_card.dart';

class DebtTile extends StatelessWidget {
  final DebtItem debt;
  final VoidCallback? onTap;
  final VoidCallback? onTogglePaid;

  const DebtTile({super.key, required this.debt, this.onTap, this.onTogglePaid});

  String get _statusLabel {
    if (debt.isPaid) return debt.isReceivable ? 'Sudah diterima' : 'Sudah dibayar';
    final relative = formatDateRelative(debt.dueDate);
    return debt.isOverdue ? relative : 'Jatuh tempo ${relative.toLowerCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final isReceivable = debt.isReceivable;
    final accent = isReceivable ? pal.income : pal.expense;
    final late = debt.isOverdue && !debt.isPaid;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FlundsCard(
        radius: 16,
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        borderColor: late ? pal.expense.withValues(alpha: 0.5) : null,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
              child: Icon(isReceivable ? Icons.call_received_rounded : Icons.call_made_rounded, color: accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    debt.partyName,
                    style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${isReceivable ? 'Piutang' : 'Utang'}, $_statusLabel',
                    style: text.bodySmall?.copyWith(
                      color: late ? pal.expense : pal.muted,
                      fontWeight: late ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatRupiahCompact(debt.amount),
                    style: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 6),
                _PaidButton(paid: debt.isPaid, onPressed: onTogglePaid),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PaidButton extends StatelessWidget {
  final bool paid;
  final VoidCallback? onPressed;

  const _PaidButton({required this.paid, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final color = paid ? pal.income : pal.primary;

    return Material(
      color: paid ? pal.incomeSoft : pal.primarySoft,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 34),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (paid) ...[
                  Icon(Icons.check, size: 14, color: color),
                  const SizedBox(width: 4),
                ],
                Text(
                  paid ? 'Lunas' : 'Tandai lunas',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
