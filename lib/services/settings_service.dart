import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _kSymbol = 'symbol';
  static const _kRange = 'range';
  static const _kInterval = 'interval';
  static const _kIndicators = 'indicators'; // json string

  Future<void> saveSymbol(String s) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kSymbol, s);
  }
  Future<String?> loadSymbol() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kSymbol);
  }

  Future<void> saveRange(String s) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kRange, s);
  }
  Future<String?> loadRange() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kRange);
  }

  Future<void> saveInterval(String s) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kInterval, s);
  }
  Future<String?> loadInterval() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kInterval);
  }

  Future<void> saveIndicators(String json) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kIndicators, json);
  }
  Future<String?> loadIndicators() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kIndicators);
  }
}
