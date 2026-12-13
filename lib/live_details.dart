import 'package:material_ui/material_ui.dart';

import 'energy_reading.dart';
import 'energy_series.dart';
import 'ui_text.dart';

class LiveDetails extends StatelessWidget {
  const LiveDetails({super.key, required this.reading});

  final EnergyReading reading;

  @override
  Widget build(BuildContext context) {
    final m = reading.details;
    final rows = <(String, String)>[];
    final technical = <(String, String)>[];
    void add(
      String label,
      String key,
      String unit, {
      double divisor = 1,
      bool detail = false,
    }) {
      final value = m[key];
      if (value != null) {
        (detail ? technical : rows).add((
          label,
          '${context.number(value / divisor, decimals: divisor == 1 ? 1 : 2)} $unit',
        ));
      }
    }

    add('PV-Erzeugung heute', 'solarTodayWh', 'kWh', divisor: 1000);
    add('Stromverbrauch heute', 'homeTodayWh', 'kWh', divisor: 1000);
    add('Netzbezug heute', 'gridImportTodayWh', 'kWh', divisor: 1000);
    add('Einspeisung heute', 'gridExportTodayWh', 'kWh', divisor: 1000);
    for (final series in [
      EnergySeries.selfSufficiency,
      EnergySeries.selfConsumption,
    ]) {
      if (series.value(reading) case final value?) {
        rows.add((series.label, '${context.number(value)} %'));
      }
    }
    add('Netzbezug gesamt', 'gridImportTotalWh', 'kWh', divisor: 1000);
    add('Einspeisung gesamt', 'gridExportTotalWh', 'kWh', divisor: 1000);
    add('Haus gesamt', 'homeTotalWh', 'kWh', divisor: 1000);
    add('Wechselrichtertemperatur', 'inverterTemperature', '°C');
    add('Batteriespannung', 'batteryVoltage', 'V');
    add('Batteriestrom', 'batteryCurrent', 'A');
    add('Batterietemperatur', 'batteryTemperature', '°C');
    add('Batterie geladen gesamt', 'batteryChargedWh', 'kWh', divisor: 1000);
    add(
      'Batterie entladen gesamt',
      'batteryDischargedWh',
      'kWh',
      divisor: 1000,
    );
    add(
      'Wechselrichter-Abgabe heute',
      'inverterTodayWh',
      'kWh',
      divisor: 1000,
      detail: true,
    );
    add(
      'Wechselrichter-Abgabe gesamt',
      'inverterTotalWh',
      'kWh',
      divisor: 1000,
      detail: true,
    );
    add('Netzfrequenz', 'gridFrequency', 'Hz', detail: true);
    for (final input in ['A', 'B']) {
      add(
        'PV-Eingang $input: Leistung',
        'solarInput${input}Watts',
        'W',
        detail: true,
      );
      add(
        'PV-Eingang $input: Spannung',
        'solarInput${input}Voltage',
        'V',
        detail: true,
      );
      add(
        'PV-Eingang $input: Energie heute',
        'solarInput${input}TodayWh',
        'kWh',
        divisor: 1000,
        detail: true,
      );
      add(
        'PV-Eingang $input: Energie gesamt',
        'solarInput${input}TotalWh',
        'kWh',
        divisor: 1000,
        detail: true,
      );
    }
    if (m['inverterState'] case final state?) {
      rows.add(('Betriebszustand (Gerätecode)', '$state'));
    }
    if (rows.isEmpty && technical.isEmpty) return const SizedBox.shrink();
    return ExpansionTile(
      title: const AppText('Weitere Messwerte'),
      children: [
        for (final (label, value) in rows)
          ListTile(dense: true, title: AppText(label), trailing: Text(value)),
        if (technical.isNotEmpty)
          ExpansionTile(
            title: const AppText('Technische Messwerte'),
            children: [
              for (final (label, value) in technical)
                ListTile(
                  dense: true,
                  title: AppText(label),
                  trailing: Text(value),
                ),
            ],
          ),
      ],
    );
  }
}
