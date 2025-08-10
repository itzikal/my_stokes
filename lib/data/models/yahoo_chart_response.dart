import 'package:json_annotation/json_annotation.dart';
part 'yahoo_chart_response.g.dart';

@JsonSerializable()
class YahooChartResponse {
  final YChart chart;
  YahooChartResponse({required this.chart});
  factory YahooChartResponse.fromJson(Map<String, dynamic> json) => _$YahooChartResponseFromJson(json);
  Map<String, dynamic> toJson() => _$YahooChartResponseToJson(this);
}

@JsonSerializable()
class YChart {
  final List<YResult>? result;
  final dynamic error;
  YChart({this.result, this.error});
  factory YChart.fromJson(Map<String, dynamic> json) => _$YChartFromJson(json);
  Map<String, dynamic> toJson() => _$YChartToJson(this);
}

@JsonSerializable()
class YResult {
  final YMeta? meta;
  final List<int>? timestamp;
  final YIndicators? indicators;
  YResult({this.meta, this.timestamp, this.indicators});
  factory YResult.fromJson(Map<String, dynamic> json) => _$YResultFromJson(json);
  Map<String, dynamic> toJson() => _$YResultToJson(this);
}

@JsonSerializable()
class YMeta {
  final String? symbol;
  final String? currency;
  YMeta({this.symbol, this.currency});
  factory YMeta.fromJson(Map<String, dynamic> json) => _$YMetaFromJson(json);
  Map<String, dynamic> toJson() => _$YMetaToJson(this);
}

@JsonSerializable()
class YIndicators {
  final List<YQuote>? quote;
  YIndicators({this.quote});
  factory YIndicators.fromJson(Map<String, dynamic> json) => _$YIndicatorsFromJson(json);
  Map<String, dynamic> toJson() => _$YIndicatorsToJson(this);
}

@JsonSerializable()
class YQuote {
  final List<double?>? open;
  final List<double?>? close;
  final List<double?>? high;
  final List<double?>? low;
  final List<int?>? volume;
  YQuote({this.open, this.close, this.high, this.low, this.volume});
  factory YQuote.fromJson(Map<String, dynamic> json) => _$YQuoteFromJson(json);
  Map<String, dynamic> toJson() => _$YQuoteToJson(this);
}

class Candle {
  final DateTime time;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;
  Candle({required this.time, required this.open, required this.high, required this.low, required this.close, required this.volume});
}

extension YResultSeries on YResult {
  List<(DateTime,double)> toCloseSeries() {
    if (timestamp == null || indicators?.quote == null || indicators!.quote!.isEmpty) return [];
    final ts = timestamp!;
    final closes = indicators!.quote!.first.close ?? [];
    final List<(DateTime,double)> out = [];
    final len = ts.length;
    for (var i=0; i<len; i++) {
      final c = i < closes.length ? closes[i] : null;
      if (c != null) {
        final dt = DateTime.fromMillisecondsSinceEpoch(ts[i] * 1000, isUtc: true).toLocal();
        out.add((dt, c));
      }
    }
    return out;
  }

  List<Candle> toCandles() {
    if (timestamp == null || indicators?.quote == null || indicators!.quote!.isEmpty) return [];
    final ts = timestamp!;
    final q = indicators!.quote!.first;
    final opens = q.open ?? [];
    final highs = q.high ?? [];
    final lows  = q.low ?? [];
    final closes = q.close ?? [];
    final vols = q.volume ?? [];
    final n = ts.length;
    final out = <Candle>[];
    for (var i=0; i<n; i++) {
      final o = i < opens.length ? opens[i] : null;
      final h = i < highs.length ? highs[i] : null;
      final l = i < lows.length ? lows[i] : null;
      final c = i < closes.length ? closes[i] : null;
      final v = i < vols.length ? vols[i] : null;
      if (o!=null && h!=null && l!=null && c!=null && v!=null) {
        out.add(Candle(
          time: DateTime.fromMillisecondsSinceEpoch(ts[i] * 1000, isUtc: true).toLocal(),
          open: o.toDouble(),
          high: h.toDouble(),
          low: l.toDouble(),
          close: c.toDouble(),
          volume: v.toDouble(),
        ));
      }
    }
    return out;
  }
}
