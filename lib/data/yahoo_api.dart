import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import 'models/yahoo_chart_response.dart';

part 'yahoo_api.g.dart';

@RestApi(baseUrl: "https://query1.finance.yahoo.com")
abstract class YahooApi {
  factory YahooApi(Dio dio, {String baseUrl}) = _YahooApi;

  @GET("/v8/finance/chart/{symbol}")
  Future<YahooChartResponse> getChart(
    @Path("symbol") String symbol,
    @Query("range") String range,
    @Query("interval") String interval,
  );
}
