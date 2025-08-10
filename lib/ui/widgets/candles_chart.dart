import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/models/yahoo_chart_response.dart';
import '../../logic/indicators.dart';

class CandlesChart extends StatelessWidget {
  final List<Candle> candles;
  final List<int> smaPeriods;
  final List<int> emaPeriods;
  final bool showSma;
  final bool showEma;
  final ValueChanged<int?>? onHoverIndex; // for crosshair

  const CandlesChart({
    super.key,
    required this.candles,
    required this.smaPeriods,
    required this.emaPeriods,
    required this.showSma,
    required this.showEma,
    this.onHoverIndex,
  });

  @override
  Widget build(BuildContext context) {
    if (candles.isEmpty) return const Center(child: Text('No data'));
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanDown: (d) => _reportIndex(constraints, d.localPosition),
          onPanUpdate: (d) => _reportIndex(constraints, d.localPosition),
          onTapDown: (d) => _reportIndex(constraints, d.localPosition),
          onTapUp: (_) => onHoverIndex?.call(null),
          child: CustomPaint(
            painter: _CandlesPainter(candles, smaPeriods, emaPeriods, showSma, showEma, null),
            size: Size.infinite,
          ),
        );
      },
    );
  }

  void _reportIndex(BoxConstraints c, Offset pos) {
    if (onHoverIndex == null) return;
    final n = candles.length;
    final padding = 8.0;
    final width = c.maxWidth - padding * 2;
    final stepX = width / max(1, n - 1);
    int idx = ((pos.dx - padding) / stepX).round().clamp(0, n - 1);
    onHoverIndex!(idx);
  }
}

class _CandlesPainter extends CustomPainter {
  final List<Candle> candles;
  final List<int> smaPeriods;
  final List<int> emaPeriods;
  final bool showSma;
  final bool showEma;
  final int? hoverIndex;
  _CandlesPainter(this.candles, this.smaPeriods, this.emaPeriods, this.showSma, this.showEma, this.hoverIndex);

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
    final candleWidth = max(2.0, width / n * 0.6);
    final stepX = width / max(1, n - 1);

    final upPaint = Paint()..style = PaintingStyle.fill..color = Colors.green;
    final downPaint = Paint()..style = PaintingStyle.fill..color = Colors.red;
    final wickPaint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1;

    for (int i = 0; i < n; i++) {
      final c = candles[i];
      final x = left + i * stepX;
      final openY = top + (maxP - c.open) * scaleY;
      final closeY = top + (maxP - c.close) * scaleY;
      final highY = top + (maxP - c.high) * scaleY;
      final lowY = top + (maxP - c.low) * scaleY;

      final isUp = c.close >= c.open;
      final bodyTop = min(openY, closeY);
      final bodyBottom = max(openY, closeY);
      final rect = Rect.fromLTWH(x - candleWidth/2, bodyTop, candleWidth, max(1, bodyBottom - bodyTop));

      wickPaint.color = isUp ? Colors.green : Colors.red;
      canvas.drawLine(Offset(x, highY), Offset(x, lowY), wickPaint);
      canvas.drawRect(rect, isUp ? upPaint : downPaint);
    }

    // Indicators
    final closes = candles.map((e) => e.close).toList();
    if (showSma) {
      final palette = [Colors.blueAccent, Colors.orangeAccent, Colors.purple, Colors.teal, Colors.brown];
      for (int pi = 0; pi < smaPeriods.length; pi++) {
        final seq = sma(closes, smaPeriods[pi]);
        final paintLine = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = palette[pi % palette.length];
        var started = false; final path = Path();
        for (int i=0;i<n;i++){
          final v = seq[i]; if (v == null) continue;
          final x = left + i * stepX;
          final y = top + (maxP - v) * scaleY;
          if (!started){ path.moveTo(x,y); started = True; } else { path.lineTo(x,y); }
        }
        if (started) canvas.drawPath(path, paintLine);
      }
    }
    if (showEma) {
      final palette = [Colors.indigo, Colors.deepOrange, Colors.cyan];
      for (int pi = 0; pi < emaPeriods.length; pi++) {
        final seq = ema(closes, emaPeriods[pi]);
        final paintLine = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = palette[pi % palette.length];
        var started = false; final path = Path();
        for (int i=0;i<n;i++){
          final v = seq[i]; if (v == null) continue;
          final x = left + i * stepX;
          final y = top + (maxP - v) * scaleY;
          if (!started){ path.moveTo(x,y); started = True; } else { path.lineTo(x,y); }
        }
        if (started) canvas.drawPath(path, paintLine);
      }
    }

    // crosshair
    if (hoverIndex != null) {
      final x = left + hoverIndex! * stepX;
      final linePaint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = Colors.grey;
      canvas.drawLine(Offset(x, top), Offset(x, top + height), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CandlesPainter old) =>
    old.candles != candles || old.hoverIndex != hoverIndex ||
    old.showSma != showSma || old.showEma != showEma ||
    old.smaPeriods != smaPeriods || old.emaPeriods != emaPeriods;
}
