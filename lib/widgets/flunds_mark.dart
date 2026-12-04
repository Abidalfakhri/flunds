import 'package:flutter/material.dart';

class FlundsMark extends StatelessWidget {
  final double size;

  const FlundsMark({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF1B5E4F),
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: const CustomPaint(painter: _MarkPainter()),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 100;
    RRect bar(double left, double top, double width, double height) => RRect.fromRectAndRadius(
          Rect.fromLTWH(left * u, top * u, width * u, height * u),
          Radius.circular(2.5 * u),
        );

    final letter = Paint()..color = Colors.white;
    canvas.drawRRect(bar(32, 26, 12, 48), letter);
    canvas.drawRRect(bar(32, 26, 38, 12), letter);
    canvas.drawRRect(bar(44, 46, 17, 11), Paint()..color = const Color(0xFFE8916D));
  }

  @override
  bool shouldRepaint(_MarkPainter old) => false;
}
