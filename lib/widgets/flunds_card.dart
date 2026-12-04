import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FlundsCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;

  /// Bayangan lembut. Dimatikan otomatis untuk kartu berwarna/tanpa garis.
  final bool elevated;

  const FlundsCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = 20,
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final padded = Padding(padding: padding, child: child);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor ?? pal.line),
    );
    final showShadow = elevated && color == null;

    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: showShadow ? pal.softShadow : const [],
        ),
        child: Material(
          color: color ?? pal.surface,
          clipBehavior: Clip.antiAlias,
          shape: shape,
          child: onTap == null ? padded : InkWell(onTap: onTap, child: padded),
        ),
      ),
    );
  }
}
