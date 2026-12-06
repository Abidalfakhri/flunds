import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FlundsCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;

  const FlundsCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final padded = Padding(padding: padding, child: child);

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: color ?? pal.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: borderColor ?? pal.line),
        ),
        child: onTap == null ? padded : InkWell(onTap: onTap, child: padded),
      ),
    );
  }
}
