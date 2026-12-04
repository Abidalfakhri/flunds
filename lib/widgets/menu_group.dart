import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'flunds_card.dart';

/// Kelompok baris menu dalam satu kartu, dengan judul kecil di atasnya.
class MenuGroup extends StatelessWidget {
  final String title;
  final List<Widget> rows;

  const MenuGroup({super.key, required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: pal.muted),
          ),
        ),
        FlundsCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 62, color: pal.line),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Baris menu. Beri [onTap] untuk baris yang bisa ditekan, atau [trailing]
/// untuk kontrol (mis. Switch) di sisi kanan.
class MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool danger;

  const MenuRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle = '',
    this.onTap,
    this.trailing,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final color = danger ? pal.expense : pal.primary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: danger ? pal.expense : null,
                    ),
                  ),
                  if (subtitle.isNotEmpty) Text(subtitle, style: text.bodySmall),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              Icon(Icons.chevron_right, color: pal.muted),
          ],
        ),
      ),
    );
  }
}
