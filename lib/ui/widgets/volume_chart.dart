import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/models/yahoo_chart_response.dart';

class VolumeChart extends StatelessWidget {
  final List<Candle> candles;
  final int? hoverIndex;
  const VolumeChart({super.key, required this.candles, this.hoverIndex});

  @override
  Widget build(BuildContext context) {
    if (candles.isEmpty) return const SizedBox.shrink();
    return CustomPaint(
      painter: _VolumePainter(candles, hoverIndex),
      size: Size.infinite,
    );
  }
}

class _VolumePainter extends CustomPainter {
  final List<Candle> candles;
  final int? hoverIndex;
  _VolumePainter(this.candles, this.hoverIndex);

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 8.0;
    final width = size.width - padding * 2;
    final height = size.height - padding * 2;
    final left = padding;
    final top = padding;

    double maxV = 0;
    for (final c in candles) { if (c.volume > maxV) maxV = c.volume; }
    if (maxV <= 0) return;

    final n = candles.length;
    final stepX = width / max(1, n - 1);
    final barW = max(2.0, stepX * 0.6);
    final scaleY = height / maxV;

    final upPaint = Paint()..style = PaintingStyle.fill..color = Colors.green.withOpacity(0.7);
    final downPaint = Paint()..style = PaintingStyle.fill..color = Colors.red.withOpacity(0.7);
    final highlight = Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = Colors.amber;

    for (int i = 0; i < n; i++) {
      final c = candles[i];
      final x = left + i * stepX;
      final h = c.volume * scaleY;
      final y = top + (height - h);
      final rect = Rect.fromLTWH(x - barW/2, y, barW, h);
      final isUp = c.close >= c.open;
      canvas.drawRect(rect, isUp ? upPaint : downPaint);

      if (hoverIndex != null && i == hoverIndex) {
        canvas.drawRect(rect.inflate(1.5), highlight);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _VolumePainter old) =>
    old.candles != candles || old.hoverIndex != hoverIndex;
}
