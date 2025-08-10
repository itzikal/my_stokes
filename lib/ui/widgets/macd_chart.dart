import 'package:flutter/material.dart';

class MacdChart extends StatelessWidget {
  final List<double?> macd;
  final List<double?> signal;
  final List<double?> hist;
  final int? hoverIndex;

  const MacdChart({super.key, required this.macd, required this.signal, required this.hist, this.hoverIndex});

  @override
  Widget build(BuildContext context) {
    if (macd.isEmpty) return const SizedBox.shrink();
    return CustomPaint(
      painter: _MacdPainter(macd, signal, hist, hoverIndex),
      size: Size.infinite,
    );
  }
}

class _MacdPainter extends CustomPainter {
  final List<double?> macd;
  final List<double?> signal;
  final List<double?> hist;
  final int? hoverIndex;
  _MacdPainter(this.macd, this.signal, this.hist, this.hoverIndex);

  @override
  void paint(Canvas canvas, Size size) {
    final pad = 8.0;
    final left = pad, top = pad, w = size.width - 2*pad, h = size.height - 2*pad;

    // compute bounds from macd/signal/hist non-nulls
    double minY = double.infinity, maxY = -double.infinity;
    final seqs = [macd, signal, hist];
    for (final seq in seqs) {
      for (final v in seq) {
        if (v == null) continue;
        if (v < minY) minY = v;
        if (v > maxY) maxY = v;
      }
    }
    if (!minY.isFinite || !maxY.isFinite || maxY <= minY) { minY = -1; maxY = 1; }
    final n = macd.length;
    final stepX = w / (n - 1);
    double toY(double v) => top + (maxY - v) * (h / (maxY - minY));

    // histogram
    final barPaintPos = Paint()..style = PaintingStyle.fill..color = Colors.green.withOpacity(0.6);
    final barPaintNeg = Paint()..style = PaintingStyle.fill..color = Colors.red.withOpacity(0.6);
    final zeroY = toY(0);
    final barW = stepX * 0.6;
    for (int i=0;i<n;i++){
      final v = hist[i];
      if (v == null) continue;
      final x = left + i * stepX;
      final y = toY(v);
      if (v >= 0) {
        canvas.drawRect(Rect.fromLTWH(x - barW/2, y, barW, zeroY - y), barPaintPos);
      } else {
        canvas.drawRect(Rect.fromLTWH(x - barW/2, zeroY, barW, y - zeroY), barPaintNeg);
      }
    }

    // macd and signal lines
    Path pathFrom(List<double?> seq) {
      final path = Path(); bool started = false;
      for (int i=0;i<n;i++){
        final v = seq[i]; if (v == null) continue;
        final x = left + i * stepX;
        final y = toY(v);
        if (!started){ path.moveTo(x,y); started = true; } else { path.lineTo(x,y); }
      }
      return path;
    }

    final pMacd = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = Colors.blue;
    final pSig  = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = Colors.orange;
    canvas.drawPath(pathFrom(macd), pMacd);
    canvas.drawPath(pathFrom(signal), pSig);

    if (hoverIndex != null) {
      final x = left + hoverIndex! * stepX;
      final cross = Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = Colors.grey;
      canvas.drawLine(Offset(x, top), Offset(x, top + h), cross);
    }
  }

  @override
  bool shouldRepaint(covariant _MacdPainter old) =>
    old.macd != macd || old.signal != signal || old.hist != hist || old.hoverIndex != hoverIndex;
}
