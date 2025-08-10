import 'dart:math';
import 'package:flutter/material.dart';

class RsiChart extends StatelessWidget {
  final List<double?> rsi;
  final int? hoverIndex;
  const RsiChart({super.key, required this.rsi, this.hoverIndex});

  @override
  Widget build(BuildContext context) {
    if (rsi.isEmpty) return const SizedBox.shrink();
    return CustomPaint(
      painter: _RsiPainter(rsi, hoverIndex),
      size: Size.infinite,
    );
  }
}

class _RsiPainter extends CustomPainter {
  final List<double?> rsi;
  final int? hoverIndex;
  _RsiPainter(this.rsi, this.hoverIndex);

  @override
  void paint(Canvas canvas, Size size) {
    final pad = 8.0;
    final left = pad, top = pad, w = size.width - 2*pad, h = size.height - 2*pad;
    final minY = 0.0, maxY = 100.0;
    final stepX = w / (rsi.length - 1);
    final path = Path();
    bool started = false;

    for (int i=0;i<rsi.length;i++){
      final v = rsi[i];
      if (v == null) continue;
      final x = left + i * stepX;
      final y = top + (maxY - v) * (h / (maxY - minY));
      if (!started){ path.moveTo(x,y); started = true; } else { path.lineTo(x,y); }
    }
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = Colors.deepPurple;
    canvas.drawPath(path, p);

    // 30/70 lines
    final guide = Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = Colors.grey;
    final y30 = top + (maxY - 30) * (h / (maxY - minY));
    final y70 = top + (maxY - 70) * (h / (maxY - minY));
    canvas.drawLine(Offset(left, y30), Offset(left + w, y30), guide);
    canvas.drawLine(Offset(left, y70), Offset(left + w, y70), guide);

    if (hoverIndex != null) {
      final x = left + hoverIndex! * stepX;
      final cross = Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = Colors.grey;
      canvas.drawLine(Offset(x, top), Offset(x, top + h), cross);
    }
  }

  @override
  bool shouldRepaint(covariant _RsiPainter old) => old.rsi != rsi || old.hoverIndex != hoverIndex;
}
