import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/models/yahoo_chart_response.dart';

class PriceOverlayIndicators extends StatelessWidget {
  final List<Candle> candles;
  final Map<String, List<double?>> series;
  final List<String> enabledKeys;
  final int? hoverIndex;

  const PriceOverlayIndicators({
    super.key,
    required this.candles,
    required this.series,
    required this.enabledKeys,
    this.hoverIndex,
  });

  @override
  Widget build(BuildContext context) {
    if (candles.isEmpty) return const SizedBox();
    return CustomPaint(
      painter: _OverlayPainter(candles, series, enabledKeys, hoverIndex: hoverIndex),
      size: Size.infinite,
    );
  }
}

class _OverlayPainter extends CustomPainter {
  final List<Candle> candles;
  final Map<String, List<double?>> series;
  final List<String> enabled;
  final int? hoverIndex;
  _OverlayPainter(this.candles, this.series, this.enabled, {this.hoverIndex});

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 8.0;
    final width = size.width - padding * 2;
    final height = size.height - padding * 2;
    final left = padding;
    final top = padding;

    double minP = double.infinity, maxP = -double.infinity;
    for (final c in candles) { minP = min(minP, c.low); maxP = max(maxP, c.high); }
    if (!minP.isFinite || !maxP.isFinite || maxP <= minP) return;
    final scaleY = height / (maxP - minP);
    final n = candles.length;
    final stepX = width / max(1, n - 1);

    final palette = [
      Colors.blueAccent,
      Colors.orangeAccent,
      Colors.purple,
      Colors.teal,
      Colors.brown,
      Colors.deepPurpleAccent,
      Colors.indigo,
    ];

    int colorIdx = 0;
    for (final key in enabled) {
      if (!series.containsKey(key)) continue;
      final arr = series[key]!;
      final path = Path();
      bool started = false;
      for (int i=0;i<n;i++) {
        final v = i < arr.length ? arr[i] : null;
        if (v == null) continue;
        final x = left + i * stepX;
        final y = top + (maxP - v) * scaleY;
        if (!started) { path.moveTo(x, y); started = true; } else { path.lineTo(x, y); }
      }
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = palette[colorIdx % palette.length];
      colorIdx++;
      canvas.drawPath(path, p);
    }

    if (hoverIndex != null) {
      final x = left + hoverIndex! * stepX;
      final cross = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.grey.withOpacity(0.7);
      canvas.drawLine(Offset(x, top), Offset(x, top + height), cross);
    }
  }

  @override
  bool shouldRepaint(covariant _OverlayPainter oldDelegate) {
    return oldDelegate.candles != candles ||
           oldDelegate.series != series ||
           oldDelegate.enabled != enabled ||
           oldDelegate.hoverIndex != hoverIndex;
  }
}
