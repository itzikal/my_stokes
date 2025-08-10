import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/yahoo_api.dart';
import 'data/repository/market_repository.dart';
import 'logic/chart_controller.dart';
import 'services/settings_service.dart';
import 'ui/home_screen.dart';

void main() {
  final dio = createDio();
  final api = YahooApi(dio);
  final repo = MarketRepository(api: api);
  final settings = SettingsService();
  runApp(MyApp(repo: repo, settings: settings));
}

class MyApp extends StatelessWidget {
  final MarketRepository repo;
  final SettingsService settings;
  const MyApp({super.key, required this.repo, required this.settings});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ChartController(repo, settings)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.blue,
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
