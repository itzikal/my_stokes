// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'yahoo_chart_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

YahooChartResponse _$YahooChartResponseFromJson(Map<String, dynamic> json) =>
    YahooChartResponse(
      chart: YChart.fromJson(json['chart'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$YahooChartResponseToJson(YahooChartResponse instance) =>
    <String, dynamic>{
      'chart': instance.chart,
    };

YChart _$YChartFromJson(Map<String, dynamic> json) => YChart(
      result: (json['result'] as List<dynamic>?)
          ?.map((e) => YResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      error: json['error'],
    );

Map<String, dynamic> _$YChartToJson(YChart instance) => <String, dynamic>{
      'result': instance.result,
      'error': instance.error,
    };

YResult _$YResultFromJson(Map<String, dynamic> json) => YResult(
      meta: json['meta'] == null
          ? null
          : YMeta.fromJson(json['meta'] as Map<String, dynamic>),
      timestamp: (json['timestamp'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      indicators: json['indicators'] == null
          ? null
          : YIndicators.fromJson(json['indicators'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$YResultToJson(YResult instance) => <String, dynamic>{
      'meta': instance.meta,
      'timestamp': instance.timestamp,
      'indicators': instance.indicators,
    };

YMeta _$YMetaFromJson(Map<String, dynamic> json) => YMeta(
      symbol: json['symbol'] as String?,
      currency: json['currency'] as String?,
    );

Map<String, dynamic> _$YMetaToJson(YMeta instance) => <String, dynamic>{
      'symbol': instance.symbol,
      'currency': instance.currency,
    };

YIndicators _$YIndicatorsFromJson(Map<String, dynamic> json) => YIndicators(
      quote: (json['quote'] as List<dynamic>?)
          ?.map((e) => YQuote.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$YIndicatorsToJson(YIndicators instance) =>
    <String, dynamic>{
      'quote': instance.quote,
    };

YQuote _$YQuoteFromJson(Map<String, dynamic> json) => YQuote(
      open: (json['open'] as List<dynamic>?)
          ?.map((e) => (e as num?)?.toDouble())
          .toList(),
      close: (json['close'] as List<dynamic>?)
          ?.map((e) => (e as num?)?.toDouble())
          .toList(),
      high: (json['high'] as List<dynamic>?)
          ?.map((e) => (e as num?)?.toDouble())
          .toList(),
      low: (json['low'] as List<dynamic>?)
          ?.map((e) => (e as num?)?.toDouble())
          .toList(),
      volume: (json['volume'] as List<dynamic>?)
          ?.map((e) => (e as num?)?.toInt())
          .toList(),
    );

Map<String, dynamic> _$YQuoteToJson(YQuote instance) => <String, dynamic>{
      'open': instance.open,
      'close': instance.close,
      'high': instance.high,
      'low': instance.low,
      'volume': instance.volume,
    };
