import 'package:material_ui/material_ui.dart';

import 'demo_samples.dart';
import 'energy_flow_diagram.dart';
import 'energy_reading.dart';
import 'energy_series.dart';
import 'home_button.dart';
import 'history_button.dart';
import 'history_page.dart';
import 'live_details.dart';
import 'ui_text.dart';

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  int _revision = 0;
  DemoScenario _scenario = DemoScenario.mixed;
  late List<EnergySample> _samples = _scenario.samples(DateTime.now());
  EnergySample get _sample => _samples.last;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const HomeButton(),
      title: const AppText('Demo mit Beispielwerten'),
    ),
    bottomNavigationBar: HistoryButton(
      onPressed: () => _openHistory(EnergySeries.solar),
    ),
    body: SafeArea(
      child: RefreshIndicator(
        onRefresh: () async => setState(() {
          _revision++;
          _samples = _scenario.samples(DateTime.now(), revision: _revision);
        }),
        child: ListView(
          padding: const EdgeInsets.all(24),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const AppText('Demo-Szenario'),
            DropdownButton<DemoScenario>(
              value: _scenario,
              isExpanded: true,
              itemHeight: null,
              items: [
                for (final scenario in DemoScenario.values)
                  DropdownMenuItem(
                    value: scenario,
                    child: AppText(scenario.label),
                  ),
              ],
              onChanged: (scenario) => setState(() {
                _scenario = scenario!;
                _revision = 0;
                _samples = _scenario.samples(DateTime.now());
              }),
            ),
            const SizedBox(height: 12),
            EnergyFlowDiagram(
              reading: _sample.energy,
              live: true,
              onSeries: _openHistory,
            ),
            LiveDetails(reading: _sample.energy),
          ],
        ),
      ),
    ),
  );

  void _openHistory(EnergySeries series) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => HistoryPage.demo(
          demoSamples: _samples,
          initialSeries: series,
          current: _sample,
        ),
      ),
    );
  }
}
