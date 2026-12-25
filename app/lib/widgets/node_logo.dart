import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tokens.dart';

/// "Node C" mark (logo option B), drawn in code.
class NodeLogo extends StatelessWidget {
  const NodeLogo({super.key, this.size = 32});
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _NodePainter()),
  );
}

class _NodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 40;
    final cyan = Paint()..color = ClColors.cyan;
    final purple = Paint()..color = ClColors.purple;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(19 * u, 20 * u), radius: 15 * u),
      math.pi * .3,
      math.pi * 1.4,
      false,
      Paint()
        ..color = ClColors.cyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * u,
    );
    canvas.drawCircle(Offset(29 * u, 8 * u), 5 * u, cyan);
    canvas.drawCircle(Offset(29 * u, 32 * u), 5 * u, purple);
    canvas.drawRect(Rect.fromLTWH(27 * u, 16 * u, 4 * u, 6 * u), purple);
  }

  @override
  bool shouldRepaint(_NodePainter oldDelegate) => false;
}
