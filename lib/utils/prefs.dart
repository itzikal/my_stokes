import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  static const _kTicker = 'ticker';
  static const _kRange = 'range';
  static const _kInterval = 'interval';
  static const _kShowCandles = 'show_candles';
  static const _kIndicators = 'indicators'; // comma-separated keys

  static Future<void> save({
    required String ticker,
    required String range,
    required String interval,
    required bool showCandles,
    required List<String> indicators,
  }) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kTicker, ticker);
    await p.setString(_kRange, range);
    await p.setString(_kInterval, interval);
    await p.setBool(_kShowCandles, showCandles);
    await p.setString(_kIndicators, indicators.join(','));
  }

  static Future<Map<String, dynamic>> load() async {
    final p = await SharedPreferences.getInstance();
    return {
      "ticker": p.getString(_kTicker) ?? "AAPL",
      "range": p.getString(_kRange) ?? "6mo",
      "interval": p.getString(_kInterval) ?? "1d",
      "showCandles": p.getBool(_kShowCandles) ?? true,
      "indicators": (p.getString(_kIndicators) ?? "SMA20,SMA50,EMA20,RSI,MACD").split(',').where((e) => e.isNotEmpty).toList(),
    };
  }
}
