import 'dart:convert';
import 'package:flutter/material.dart';
import '../data/repository/market_repository.dart';
import '../data/models/yahoo_chart_response.dart';
import '../services/settings_service.dart';
import 'indicators.dart';

class ChartController extends ChangeNotifier {
  final MarketRepository repo;
  final SettingsService settings;

  ChartController(this.repo, this.settings);

  String _symbol = "AAPL";
  String get symbol => _symbol;
  set symbol(String v) { _symbol = v.toUpperCase(); notifyListeners(); }

  String _range = "6mo";
  String get range => _range;
  set range(String v) { _range = v; notifyListeners(); }

  String _interval = "1d";
  String get interval => _interval;
  set interval(String v) { _interval = v; notifyListeners(); }

  bool _loading = false;
  bool get loading => _loading;

  YResult? _result;
  YResult? get result => _result;

  String? _error;
  String? get error => _error;

  int? _hoverIndex; // for crosshair
  int? get hoverIndex => _hoverIndex;
  set hoverIndex(int? v) { _hoverIndex = v; notifyListeners(); }

  // Indicator settings (persisted as JSON)
  // visible indicators
  bool showSma = true;
  bool showEma = false;
  bool showRsi = true;
  bool showMacd = true;
  // periods
  List<int> smaPeriods = [15,20,50,100,200];
  List<int> emaPeriods = [20,50];

  Future<void> init() async {
    // load persisted settings
    _symbol = await settings.loadSymbol() ?? _symbol;
    _range  = await settings.loadRange()  ?? _range;
    _interval = await settings.loadInterval() ?? _interval;
    final indicatorsJson = await settings.loadIndicators();
    if (indicatorsJson != null) {
      try {
        final m = jsonDecode(indicatorsJson) as Map<String, dynamic>;
        showSma = m['showSma'] ?? showSma;
        showEma = m['showEma'] ?? showEma;
        showRsi = m['showRsi'] ?? showRsi;
        showMacd = m['showMacd'] ?? showMacd;
        smaPeriods = (m['sma'] as List?)?.map((e)=> e as int).toList() ?? smaPeriods;
        emaPeriods = (m['ema'] as List?)?.map((e)=> e as int).toList() ?? emaPeriods;
      } catch (_) {}
    }
  }

  Future<void> persistBasics() async {
    await settings.saveSymbol(_symbol);
    await settings.saveRange(_range);
    await settings.saveInterval(_interval);
    await settings.saveIndicators(jsonEncode({
      "showSma": showSma,
      "showEma": showEma,
      "showRsi": showRsi,
      "showMacd": showMacd,
      "sma": smaPeriods,
      "ema": emaPeriods,
    }));
  }

  Future<void> load() async {
    _loading = true; _error = null; notifyListeners();
    try {
      final r = await repo.fetchChart(_symbol, range: _range, interval: _interval);
      if (r == null) {
        _error = "No data for $_symbol";
      } else {
        _result = r;
        await persistBasics();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Map<String, dynamic> summarizeForAi({int lastN = 180}) {
    final series = _result?.toCloseSeries() ?? [];
    final take = series.length > lastN ? series.sublist(series.length - lastN) : series;
    final closes = take.map((e) => e.$2).toList();
    final dates = take.map((e) => e.$1.toIso8601String()).toList();

    double min = double.infinity, max = -double.infinity;
    for (final v in closes) { if (v < min) min = v; if (v > max) max = v; }
    final changePct = closes.isNotEmpty ? ((closes.last - closes.first) / closes.first) * 100.0 : 0.0;

    return {
      "symbol": _symbol,
      "range": _range, "interval": _interval,
      "points": List.generate(closes.length, (i) => {"date": dates[i], "close": closes[i]}),
      "min": min.isFinite ? min : null, "max": max.isFinite ? max : null,
      "changePct": changePct, "count": closes.length,
    };
  }
}
