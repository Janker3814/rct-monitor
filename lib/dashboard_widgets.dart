import 'package:material_ui/material_ui.dart';

import 'energy_reading.dart';
import 'energy_palette.dart';
import 'energy_series.dart';
import 'ui_text.dart';
import 'wallbox_monitor.dart';

class EnergyOverview extends StatelessWidget {
  const EnergyOverview({
    super.key,
    required this.sample,
    required this.live,
    required this.label,
  });
  final EnergySample? sample;
  final bool live;
  final String label;
  @override
  Widget build(BuildContext context) {
    final energy = sample?.energy;
    final theme = Theme.of(context);
    final today = energy?.details['inverterTodayWh'];
    final charge = energy?.batteryCharge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            AppText(
              'Deine Energie',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Chip(
              avatar: Icon(live ? Icons.sensors : Icons.schedule, size: 16),
              label: AppText(live ? 'Live' : 'Letzter Stand'),
            ),
          ],
        ),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff174f43), Color(0xff0e302b)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.wb_sunny_outlined, color: Color(0xffffd78e)),
                  SizedBox(width: 10),
                  Expanded(
                    child: AppText(
                      'Solarleistung',
                      style: TextStyle(color: Color(0xffd0e7dc)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(
                  energy?.solarWatts == null
                      ? '—'
                      : '${context.number(energy!.solarWatts! / 1000, decimals: 2)} kW',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              AppText(
                live
                    ? 'Energie vom eigenen Dach'
                    : 'Letzter bekannter Messwert',
                style: const TextStyle(color: Color(0xffd0e7dc)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow =
                constraints.maxWidth < 320 ||
                MediaQuery.textScalerOf(context).scale(14) > 20;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (icon, title, value) in [
                  (
                    Icons.bolt_outlined,
                    'AC-Ertrag heute',
                    today == null
                        ? '—'
                        : '${context.number(today / 1000, decimals: 1)} kWh',
                  ),
                  (
                    Icons.battery_5_bar_outlined,
                    'Batterie',
                    charge == null ? '—' : '${context.number(charge * 100)} %',
                  ),
                ])
                  SizedBox(
                    width: narrow
                        ? constraints.maxWidth
                        : (constraints.maxWidth - 12) / 2,
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: .5,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            icon,
                            size: 22,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          AppText(title, style: theme.textTheme.labelLarge),
                          const SizedBox(height: 4),
                          Text(
                            value,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class HuaweiDashboardHeader extends StatelessWidget {
  const HuaweiDashboardHeader({
    super.key,
    required this.sample,
    required this.live,
  });

  final EnergySample? sample;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'Deine Energie',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        AppText(
          sample?.energy.details.containsKey('siteInverterWatts') ?? false
              ? 'Gesamte Anlage über Huawei EMMA'
              : 'Huawei SUN2000',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        AppText(
          live ? 'Live' : 'Letzter Stand',
          style: theme.textTheme.labelMedium,
        ),
      ],
    );
  }
}

class HuaweiDailySummary extends StatelessWidget {
  const HuaweiDailySummary({super.key, required this.reading, this.onSeries});
  final EnergyReading? reading;
  final ValueChanged<EnergySeries>? onSeries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = reading?.details;
    final siteAc = data?['siteInverterTodayWh'];
    final items = [
      (
        'PV-Erzeugung heute',
        'solarTodayWh',
        Icons.wb_sunny_outlined,
        EnergySeries.solarToday,
        EnergyAccent.solar,
      ),
      (
        'Stromverbrauch heute',
        'homeTodayWh',
        Icons.home_outlined,
        EnergySeries.homeToday,
        EnergyAccent.home,
      ),
      (
        'Netzbezug heute',
        'gridImportTodayWh',
        Icons.south_west,
        EnergySeries.gridImportToday,
        EnergyAccent.grid,
      ),
      (
        'Einspeisung heute',
        'gridExportTodayWh',
        Icons.north_east,
        EnergySeries.gridExportToday,
        EnergyAccent.grid,
      ),
      (
        siteAc == null ? 'AC-Ertrag heute' : 'AC-Ertrag der Anlage heute',
        siteAc == null ? 'inverterTodayWh' : 'siteInverterTodayWh',
        Icons.bolt_outlined,
        null,
        EnergyAccent.solar,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText('Heute', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            final columns = (constraints.maxWidth / (146 * scale))
                .floor()
                .clamp(1, 3);
            const gap = 8.0;
            final width =
                (constraints.maxWidth - (columns - 1) * gap) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final (label, key, icon, series, accent) in items)
                  SizedBox(
                    width: width,
                    child: Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: series != null && onSeries != null
                            ? () => onSeries!(series)
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(icon, color: accent.of(context), size: 20),
                              const SizedBox(height: 6),
                              AppText(label, style: theme.textTheme.bodySmall),
                              const SizedBox(height: 3),
                              Text(
                                switch (data?[key]) {
                                  final value? =>
                                    '${context.number(value / 1000, decimals: 2)} kWh',
                                  null => '—',
                                },
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: accent.of(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class WallboxOverview extends StatelessWidget {
  const WallboxOverview({
    super.key,
    required this.monitor,
    required this.sample,
    required this.live,
    required this.onTap,
  });

  final WallboxMonitor monitor;
  final EnergySample? sample;
  final bool live;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: monitor,
    builder: (context, _) {
      final details = sample?.energy.details ?? const <String, num>{};
      final direct = monitor.connection != null;
      final viaEmma = !direct && details['wallboxPresent'] == 1;
      final watts = viaEmma ? details['wallboxWatts'] : monitor.reading?.watts;
      final stale = viaEmma ? !live : monitor.error != null;
      final accent = EnergyAccent.wallbox.of(context);
      return Material(
        borderRadius: BorderRadius.circular(15),
        color: Theme.of(context).colorScheme.surface,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(Icons.ev_station_outlined, color: accent),
          title: AppText('Wallbox', style: TextStyle(color: accent)),
          subtitle: AppText(
            stale
                ? 'Letzter bekannter Messwert'
                : viaEmma
                ? _chargerStatus(details['wallboxStatus']) ??
                      'Über Huawei EMMA verbunden'
                : direct
                ? 'Direkt verbunden'
                : 'Wallbox suchen',
          ),
          trailing: watts == null
              ? const Icon(Icons.chevron_right)
              : Text(
                  '${context.number(watts / 1000, decimals: 1)} kW',
                  style: TextStyle(color: accent, fontWeight: FontWeight.w700),
                ),
          onTap: onTap,
        ),
      );
    },
  );
}

class WallboxCard extends StatelessWidget {
  const WallboxCard({
    super.key,
    required this.monitor,
    required this.onConfigure,
    this.siteSample,
    this.siteLive = false,
    this.refreshSite,
  });
  final WallboxMonitor monitor;
  final VoidCallback onConfigure;
  final EnergySample? siteSample;
  final bool siteLive;
  final Future<void> Function()? refreshSite;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: monitor,
    builder: (context, _) {
      final theme = Theme.of(context);
      final details = siteSample?.energy.details ?? const <String, num>{};
      final direct = monitor.connection != null;
      final viaEmma = !direct && details['wallboxPresent'] == 1;
      final watts = viaEmma ? details['wallboxWatts'] : monitor.reading?.watts;
      final configured = direct || viaEmma;
      final stale = viaEmma ? !siteLive : monitor.error != null;
      final lastSuccess = viaEmma ? siteSample?.time : monitor.lastSuccess;
      final status = viaEmma ? _chargerStatus(details['wallboxStatus']) : null;
      final total = viaEmma ? details['wallboxTotalWh'] : null;
      final temperature = viaEmma ? details['wallboxTemperature'] : null;
      final volts = viaEmma
          ? [
              for (var index = 1; index <= 3; index++)
                details['wallboxVolts$index'],
            ]
          : monitor.reading?.volts;
      final amps = viaEmma
          ? [
              for (var index = 1; index <= 3; index++)
                details['wallboxAmps$index'],
            ]
          : monitor.reading?.amps;
      final supplyVolts = [
        for (var index = 1; index <= 3; index++)
          viaEmma ? details['wallboxSupplyVolts$index'] : null,
      ];
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.ev_station_outlined,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText('Wallbox', style: theme.textTheme.titleLarge),
                        AppText(
                          viaEmma
                              ? 'Huawei SCharger über EMMA'
                              : configured
                              ? 'Huawei SCharger'
                              : 'Nicht verbunden',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: monitor.busy ? null : onConfigure,
                    tooltip: context.tr('Wallbox verbinden'),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (configured) ...[
                Text(
                  watts == null
                      ? '—'
                      : '${context.number(watts / 1000, decimals: 1)} kW',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                AppText(
                  stale
                      ? 'Letzter bekannter Messwert'
                      : status ??
                            (watts == null
                                ? 'Ladeleistung unbekannt'
                                : watts > 0
                                ? 'Ladevorgang aktiv'
                                : 'Keine Ladeleistung'),
                ),
                if (lastSuccess case final time?)
                  Text(
                    context.readingTime(time),
                    style: theme.textTheme.bodySmall,
                  ),
                if (total != null)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const AppText('Insgesamt geladen'),
                    trailing: Text(
                      '${context.number(total / 1000, decimals: 2)} kWh',
                    ),
                  ),
                if (temperature != null)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const AppText('Wallbox-Temperatur'),
                    trailing: Text(
                      '${context.number(temperature, decimals: 1)} °C',
                    ),
                  ),
                if (volts != null && amps != null)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: const AppText('Phasenwerte'),
                    children: [
                      for (var index = 0; index < 3; index++)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('L${index + 1}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (supplyVolts[index] case final supply?)
                                Text(
                                  '${context.tr('Eingang')} ${context.number(supply, decimals: 1)} V',
                                ),
                              Text(
                                '${viaEmma ? '${context.tr('Ausgang')} ' : ''}'
                                '${volts[index] == null ? '—' : context.number(volts[index]!, decimals: 1)} V · ${amps[index] == null ? '—' : context.number(amps[index]!, decimals: 1)} A',
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                if (direct && monitor.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: AppText(monitor.error!),
                  ),
                TextButton.icon(
                  onPressed: monitor.busy
                      ? null
                      : (viaEmma ? refreshSite : monitor.refresh),
                  icon: const Icon(Icons.refresh),
                  label: const AppText('Wallbox aktualisieren'),
                ),
              ] else ...[
                const AppText(
                  'Ladeleistung und Phasenwerte direkt aus deiner Wallbox.',
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onConfigure,
                  icon: const Icon(Icons.add_link),
                  label: const AppText('Wallbox verbinden'),
                ),
              ],
              if (monitor.busy) const LinearProgressIndicator(),
            ],
          ),
        ),
      );
    },
  );
}

String? _chargerStatus(num? code) => switch (code) {
  0 => 'Bereit',
  1 => 'Fahrzeug verbunden',
  2 || 6 || 10 => 'Wartet auf Ladestart',
  3 || 11 => 'Ladevorgang aktiv',
  4 => 'Ladevorgang beendet',
  5 || 9 => 'Wallbox meldet eine Störung',
  7 => 'Wallbox wird aktualisiert',
  8 => 'Ladevorgang startet',
  _ => null,
};
