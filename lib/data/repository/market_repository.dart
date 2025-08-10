import 'package:dio/dio.dart';
import '../yahoo_api.dart';
import '../models/yahoo_chart_response.dart';

class MarketRepository {
  final YahooApi api;
  MarketRepository({required this.api});

  Future<YResult?> fetchChart(String symbol, {String range = "6mo", String interval = "1d"}) async {
    final resp = await api.getChart(symbol, range, interval);
    final results = resp.chart.result;
    if (results == null || results.isEmpty) return null;
    return results.first;
  }
}

Dio createDio() => Dio(BaseOptions(
  connectTimeout: const Duration(seconds: 15),
  receiveTimeout: const Duration(seconds: 20),
  headers: {"User-Agent": "stock-bot-pro/1.1"}
));
