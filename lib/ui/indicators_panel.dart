import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/chart_controller.dart';

class IndicatorsPanel extends StatefulWidget {
  const IndicatorsPanel({super.key});

  @override
  State<IndicatorsPanel> createState() => _IndicatorsPanelState();
}

class _IndicatorsPanelState extends State<IndicatorsPanel> {
  late TextEditingController _smaCtrl;
  late TextEditingController _emaCtrl;

  @override
  void initState() {
    super.initState();
    final vm = context.read<ChartController>();
    _smaCtrl = TextEditingController(text: vm.smaPeriods.join(','));
    _emaCtrl = TextEditingController(text: vm.emaPeriods.join(','));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChartController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          title: const Text('Show SMA'),
          value: vm.showSma,
          onChanged: (v){ setState(()=> vm.showSma = v); },
        ),
        TextField(
          controller: _smaCtrl,
          decoration: const InputDecoration(labelText: 'SMA periods (comma-separated)', border: OutlineInputBorder()),
          onSubmitted: (_) => _apply(vm),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          title: const Text('Show EMA'),
          value: vm.showEma,
          onChanged: (v){ setState(()=> vm.showEma = v); },
        ),
        TextField(
          controller: _emaCtrl,
          decoration: const InputDecoration(labelText: 'EMA periods (comma-separated)', border: OutlineInputBorder()),
          onSubmitted: (_) => _apply(vm),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          title: const Text('Show RSI'),
          value: vm.showRsi,
          onChanged: (v){ setState(()=> vm.showRsi = v); },
        ),
        SwitchListTile(
          title: const Text('Show MACD'),
          value: vm.showMacd,
          onChanged: (v){ setState(()=> vm.showMacd = v); },
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () async {
            _apply(vm);
            await vm.persistBasics();
            if (context.mounted) Navigator.pop(context);
          },
          icon: const Icon(Icons.save),
          label: const Text('Save'),
        )
      ],
    );
  }

  void _apply(ChartController vm) {
    vm.smaPeriods = _parsePeriods(_smaCtrl.text, fallback: vm.smaPeriods);
    vm.emaPeriods = _parsePeriods(_emaCtrl.text, fallback: vm.emaPeriods);
  }

  List<int> _parsePeriods(String s, {required List<int> fallback}) {
    try {
      final arr = s.split(',').map((e)=> int.parse(e.trim())).where((e)=> e>0).toList();
      if (arr.isEmpty) return fallback;
      return arr;
    } catch (_) { return fallback; }
  }
}
