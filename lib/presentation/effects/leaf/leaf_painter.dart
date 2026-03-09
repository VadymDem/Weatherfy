import 'package:flutter/material.dart';
import 'dart:math';

import 'leaf.dart';

class LeafPainter extends CustomPainter {
  final List<Leaf> leaves;

  LeafPainter(this.leaves);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final leaf in leaves) {
      leaf.update(size);
      paint.color = leaf.color.withOpacity(0.6);

      canvas.save();
      canvas.translate(leaf.x, leaf.y);
      canvas.rotate(leaf.angle);

      // Leaf Path — капля
      final path = Path();
      path.moveTo(0, 0);
      path.quadraticBezierTo(
          leaf.size * 0.3, -leaf.size * 0.5, leaf.size * 0.6, 0);
      path.quadraticBezierTo(
          leaf.size * 0.3, leaf.size * 0.5, 0, 0);
      path.close();

      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
