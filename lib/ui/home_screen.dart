import 'package:flutter/material.dart';
import 'package:my_stocks/data/models/yahoo_chart_response.dart';
import 'package:provider/provider.dart';
import '../logic/chart_controller.dart';
import '../logic/indicators.dart';
import '../ui/widgets/candles_chart.dart';
import '../ui/widgets/volume_chart.dart';
import '../ui/widgets/rsi_chart.dart';
import '../ui/widgets/macd_chart.dart';
import '../services/openai_service.dart';
import 'indicators_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _tickerCtrl = TextEditingController(text: "AAPL");
  final _questionCtrl = TextEditingController();
  String? _aiAnswer;
  bool _asking = false;

  final ranges = const ["1mo","3mo","6mo","1y","2y","5y","max"];
  final intervals = const ["1d","1wk","1mo"];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final vm = context.read<ChartController>();
      await vm.init();
      _tickerCtrl.text = vm.symbol;
      await vm.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChartController>();
    final candles = vm.result?.toCandles() ?? [];
    final closes = candles.map((e) => e.close).toList();

    // Precompute RSI/MACD once per build (simple approach)
    final rsiSeq = vm.showRsi ? rsi(closes) : const <double>[];
    final macdRes = vm.showMacd ? macd(closes) : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Bot Pro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: (){
              showModalBottomSheet(
                context: context,
                useSafeArea: true,
                isScrollControlled: true,
                builder: (_) => Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: SingleChildScrollView(child: IndicatorsPanel()),
                ),
              );
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _tickerCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Ticker (e.g., AAPL)',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _load(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: vm.range,
                    items: ranges.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v){ if (v!=null) vm.range = v; },
                    decoration: const InputDecoration(labelText: 'Range', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: vm.interval,
                    items: intervals.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v){ if (v!=null) vm.interval = v; },
                    decoration: const InputDecoration(labelText: 'Interval', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: vm.loading ? null : () => _load(context),
                  child: vm.loading ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Load'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text("Symbol: ${vm.symbol}  •  Range: ${vm.range}  •  Interval: ${vm.interval}"),
            const SizedBox(height: 8),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Expanded(
                        flex: 7,
                        child: Stack(
                          children: [
                            CandlesChart(
                              candles: candles,
                              smaPeriods: vm.smaPeriods,
                              emaPeriods: vm.emaPeriods,
                              showSma: vm.showSma,
                              showEma: vm.showEma,
                              onHoverIndex: (idx){ vm.hoverIndex = idx; },
                            ),
                            if (vm.hoverIndex != null && vm.hoverIndex! < candles.length)
                              Align(
                                alignment: Alignment.topLeft,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  margin: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.surface.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: Theme.of(context).dividerColor),
                                  ),
                                  child: DefaultTextStyle(
                                    style: const TextStyle(fontSize: 12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${candles[vm.hoverIndex!].time}'),
                                        Text('O: ${candles[vm.hoverIndex!].open.toStringAsFixed(2)}  '
                                             'H: ${candles[vm.hoverIndex!].high.toStringAsFixed(2)}  '
                                             'L: ${candles[vm.hoverIndex!].low.toStringAsFixed(2)}  '
                                             'C: ${candles[vm.hoverIndex!].close.toStringAsFixed(2)}'),
                                        Text('Vol: ${candles[vm.hoverIndex!].volume.toStringAsFixed(0)}'),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 80,
                        child: VolumeChart(candles: candles, hoverIndex: vm.hoverIndex),
                      ),
                      const SizedBox(height: 4),
                      if (vm.showRsi)
                        SizedBox(
                          height: 100,
                          child: RsiChart(rsi: rsiSeq, hoverIndex: vm.hoverIndex),
                        ),
                      if (vm.showMacd && macdRes != null)
                        SizedBox(
                          height: 120,
                          child: MacdChart(macd: macdRes.macd, signal: macdRes.signal, hist: macdRes.hist, hoverIndex: vm.hoverIndex),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _questionCtrl,
              decoration: const InputDecoration(
                labelText: 'שאלה לבוט (למשל: יחס המחיר ל-EMA50 ו-MACD?)',
                border: OutlineInputBorder(),
              ),
              minLines: 1,
              maxLines: 3,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: _asking ? null : () => _askAi(context),
                  icon: _asking ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.smart_toy_outlined),
                  label: const Text('שאל את הבוט'),
                ),
                const SizedBox(width: 12),
                if (_aiAnswer != null)
                  Expanded(child: Text(_aiAnswer!, style: const TextStyle(fontSize: 14)))
              ],
            )
          ],
        ),
      ),
    );
  }

  Future<void> _load(BuildContext context) async {
    final vm = context.read<ChartController>();
    vm.symbol = _tickerCtrl.text.trim().toUpperCase();
    await vm.load();
  }

  Future<void> _askAi(BuildContext context) async {
    final vm = context.read<ChartController>();
    final series = vm.summarizeForAi();
    setState(()=> _asking = true);
    try {
      final answer = await OpenAIService().analyzeSeries(
        seriesSummary: series,
        userQuestion: _questionCtrl.text.trim().isEmpty ? "Describe trend and relation to SMA/EMA/RSI/MACD." : _questionCtrl.text.trim(),
      );
      setState(()=> _aiAnswer = answer);
    } catch (e) {
      setState(()=> _aiAnswer = "OpenAI error: $e");
    } finally {
      setState(()=> _asking = false);
    }
  }
}
