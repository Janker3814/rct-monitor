import 'dart:math' as math;

import 'energy_reading.dart';

enum DemoScenario {
  mixed(
    'Wechselhaft mit Akku',
    [0, 420, 1500, 2700, 3900, 2600, 4550, 4820],
    homeEnd: 1420,
    battery: (charge: 1350, discharge: 500, startSoc: .58),
  ),
  sunny(
    'Sonnig ohne Akku',
    [0, 750, 2150, 3650, 5000, 6100, 6600, 6900],
    homeEnd: 850,
    homeScale: .7,
  ),
  cloudy(
    'Bewölkt mit Netzbezug',
    [0, 80, 260, 120, 450, 180, 680, 510],
    homeEnd: 2250,
    homeScale: 1.15,
    battery: (charge: 800, discharge: 700, startSoc: .25),
  ),
  evening(
    'Abends mit Akku',
    [
      0,
      550,
      1700,
      3000,
      4200,
      4900,
      5200,
      5100,
      4650,
      3600,
      2200,
      800,
      0,
      0,
      0,
      0,
    ],
    homeEnd: 1800,
    battery: (charge: 2200, discharge: 2400, startSoc: .60),
  );

  const DemoScenario(
    this.label,
    this.solarWattsAtHour, {
    required this.homeEnd,
    this.homeScale = 1,
    this.battery,
  });

  final String label;
  final List<double> solarWattsAtHour;
  final double homeEnd;
  final double homeScale;
  final ({double charge, double discharge, double startSoc})? battery;

  static const _sampleMinutes = 5;
  static const _intervalHours = _sampleMinutes / 60;
  static const _capacityAh = 50.0;
  static const _nominalVoltage = 220.0;
  static const _capacityWh = _capacityAh * _nominalVoltage;
  static const _minCharge = .10;
  static const _maxCharge = .95;
  static const _batteryEfficiency = .96;
  static const _inverterEfficiency = .96;

  static const _houseWattsAtHour = <double>[
    310,
    280,
    270,
    260,
    260,
    290,
    420,
    1200,
    620,
    480,
    720,
    570,
    1950,
    1300,
    680,
    520,
    670,
    940,
    1800,
    2200,
    1400,
    1800,
  ];

  List<EnergySample> samples(DateTime date, {int revision = 0}) {
    // Each power reading applies until the next sample. The counters and
    // state of charge all advance with this same five-minute interval.
    const sunriseHour = 6;
    final endHour = sunriseHour + solarWattsAtHour.length - 1;
    final midnight = DateTime(date.year, date.month, date.day);
    final variation = (revision % 5) * 90.0;
    final houseProfile = [
      for (final watts in _houseWattsAtHour.take(endHour)) watts * homeScale,
      homeEnd + (solarWattsAtHour.last == 0 ? variation / 2 : 0),
    ];
    final solarProfile = [
      ...solarWattsAtHour.take(solarWattsAtHour.length - 1),
      solarWattsAtHour.last + (solarWattsAtHour.last > 0 ? variation : 0),
    ];
    final batteryProfile = battery;
    const reserveWh = _capacityWh * _minCharge;
    const maximumWh = _capacityWh * _maxCharge;
    var storedWh = (batteryProfile?.startSoc ?? 0) * _capacityWh;
    var solarWh = 0.0;
    var homeWh = 0.0;
    var gridImportWh = 0.0;
    var gridExportWh = 0.0;
    var chargedWh = 180000.0;
    var dischargedWh = 162000.0;
    final samples = <EnergySample>[];
    for (var minute = 0; minute <= endHour * 60; minute += _sampleMinutes) {
      final solar = _interpolate(
        solarProfile,
        math.max(0, minute - sunriseHour * 60),
      );
      final home = _interpolate(houseProfile, minute);
      final surplus = solar - home / _inverterEfficiency;
      var batteryWatts = 0.0;
      if (batteryProfile != null) {
        final chargeLimit =
            (maximumWh - storedWh) / (_intervalHours * _batteryEfficiency);
        final dischargeLimit =
            (storedWh - reserveWh) * _batteryEfficiency / _intervalHours;
        batteryWatts = surplus > 0
            ? -math.min(surplus, math.min(batteryProfile.charge, chargeLimit))
            : math.min(
                -surplus,
                math.min(batteryProfile.discharge, dischargeLimit),
              );
      }
      final inverter = (solar + batteryWatts) * _inverterEfficiency;
      final balance = home - inverter;
      final grid = balance.abs() < .000001 ? 0.0 : balance;

      samples.add((
        time: midnight.add(Duration(minutes: minute)),
        energy: EnergyReading(
          serial: 'RCT-DEMO-$name',
          inverterAcWatts: inverter,
          solarWatts: solar,
          gridWatts: grid,
          homeWatts: home,
          batteryCharge: batteryProfile == null ? null : storedWh / _capacityWh,
          batteryWatts: batteryProfile == null ? null : batteryWatts,
          batteryCapacityAh: batteryProfile == null ? null : _capacityAh,
          batteryCount: batteryProfile == null ? 0 : 1,
          details: {
            'solarTodayWh': solarWh,
            'homeTodayWh': homeWh,
            'gridImportTodayWh': gridImportWh,
            'gridExportTodayWh': gridExportWh,
            if (batteryProfile != null) ...{
              'batteryVoltage': _nominalVoltage,
              'batteryTemperature': 21 + 3 * minute / (endHour * 60),
              'batteryChargedWh': chargedWh,
              'batteryDischargedWh': dischargedWh,
            },
          },
        ),
      ));

      solarWh += solar * _intervalHours;
      homeWh += home * _intervalHours;
      gridImportWh += math.max(0, grid) * _intervalHours;
      gridExportWh += math.max(0, -grid) * _intervalHours;
      if (batteryProfile != null) {
        final charged = math.max(0, -batteryWatts) * _intervalHours;
        final discharged = math.max(0, batteryWatts) * _intervalHours;
        chargedWh += charged;
        dischargedWh += discharged;
        storedWh =
            (storedWh +
                    charged * _batteryEfficiency -
                    discharged / _batteryEfficiency)
                .clamp(reserveWh, maximumWh);
      }
    }
    return samples;
  }

  static double _interpolate(List<double> values, int minute) {
    final hour = minute ~/ 60;
    if (hour >= values.length - 1) return values.last;
    return values[hour] +
        (values[hour + 1] - values[hour]) * (minute % 60) / 60;
  }
}
