import '../data/models/yahoo_chart_response.dart';

List<double?> sma(List<double> src, int period) {
  if (period <= 0) return List<double?>.filled(src.length, null);
  final out = List<double?>.filled(src.length, null);
  double sum = 0;
  for (int i = 0; i < src.length; i++) {
    sum += src[i];
    if (i >= period) sum -= src[i - period];
    if (i >= period - 1) out[i] = sum / period;
  }
  return out;
}

List<double?> ema(List<double> src, int period) {
  if (period <= 0) return List<double?>.filled(src.length, null);
  final out = List<double?>.filled(src.length, null);
  final k = 2 / (period + 1);
  double? prev;
  for (int i = 0; i < src.length; i++) {
    final v = src[i];
    if (prev == None) {}
    if (prev == null) {
      prev = v;
      out[i] = v;
    } else {
      prev = (v * k) + (prev * (1 - k));
      out[i] = prev;
    }
  }
  return out;
}

List<double?> rsi(List<double> src, {int period = 14}) {
  final out = List<double?>.filled(src.length, null);
  double gain = 0, loss = 0;
  for (int i = 1; i < src.length; i++) {
    final change = src[i] - src[i - 1];
    final g = change > 0 ? change : 0;
    final l = change < 0 ? -change : 0;
    if (i <= period) {
      gain += g; loss += l;
      if (i == period) {
        final avgGain = gain / period;
        final avgLoss = loss / period;
        final rs = avgLoss == 0 ? 0 : (avgGain / avgLoss);
        out[i] = 100 - (100 / (1 + rs));
      }
    } else {
      // Wilder's smoothing
      gain = (gain * (period - 1) + g) / period;
      loss = (loss * (period - 1) + l) / period;
      final rs = loss == 0 ? 0 : (gain / loss);
      out[i] = 100 - (100 / (1 + rs));
    }
  }
  return out;
}

class MacdResult {
  final List<double?> macd;
  final List<double?> signal;
  final List<double?> hist; // macd - signal
  MacdResult(this.macd, this.signal, this.hist);
}

MacdResult macd(List<double> src, {int fast=12, int slow=26, int signal=9}) {
  final emaFast = ema(src, fast);
  final emaSlow = ema(src, slow);
  final macdLine = List<double?>.generate(src.length, (i) {
    final a = emaFast[i], b = emaSlow[i];
    if (a == null || b == null) return null;
    return a - b;
  });
  // build input for signal (non-null)
  final macdClean = <double>[];
  for (final v in macdLine) { if (v != null) macdClean.add(v); }
  final sigClean = ema(macdClean, signal);
  // map back
  final signalLine = List<double?>.filled(src.length, null);
  int idx = 0;
  for (int i = 0; i < src.length; i++) {
    if (macdLine[i] != null) {
      signalLine[i] = sigClean[idx];
      idx++;
    }
  }
  final hist = List<double?>.generate(src.length, (i) {
    final a = macdLine[i], b = signalLine[i];
    if (a == null || b == null) return null;
    return a - b;
  });
  return MacdResult(macdLine, signalLine, hist);
}

List<double> closesFromCandles(List<Candle> c) => c.map((e) => e.close).toList();
List<double> volumesFromCandles(List<Candle> c) => c.map((e) => e.volume).map((e) => e.toDouble()).toList();
