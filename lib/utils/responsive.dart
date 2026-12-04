import 'package:flutter/material.dart';

class Breakpoints {
  static const compact = 600.0;
  static const expanded = 1240.0;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  bool get isExpanded => screenWidth >= Breakpoints.expanded;

  bool get useRailNavigation => screenWidth >= Breakpoints.compact;

  int get gridColumns {
    if (isExpanded) return 3;
    if (useRailNavigation) return 2;
    return 1;
  }
}

class ContentBounds extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ContentBounds({
    super.key,
    required this.child,
    this.maxWidth = 720,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class ResponsiveWrap extends StatelessWidget {
  final int columns;
  final double gap;
  final List<Widget> children;

  const ResponsiveWrap({
    super.key,
    required this.children,
    this.columns = 2,
    this.gap = 10,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
