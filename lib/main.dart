import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'ui_text.dart';

import 'app_settings.dart';
import 'demo_page.dart';
import 'energy_archive.dart';
import 'energy_flow_diagram.dart';
import 'energy_series.dart';
import 'history_button.dart';
import 'history_page.dart';
import 'inverter_discovery.dart';
import 'live_details.dart';
import 'monitor.dart';
import 'rct_client.dart';
import 'settings_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettings();
  unawaited(settings.restore());
  runApp(RctMonitorApp(archive: EnergyArchive.shared, settings: settings));
}

class RctMonitorApp extends StatelessWidget {
  const RctMonitorApp({
    super.key,
    this.read = readEnergyFlow,
    this.discover = discoverInverters,
    this.archive,
    this.settings,
  });

  final InverterReader read;
  final InverterDiscovery discover;
  final EnergyArchive? archive;
  final AppSettings? settings;

  @override
  Widget build(BuildContext context) {
    final settings = this.settings;
    return settings == null
        ? _application()
        : ListenableBuilder(
            listenable: settings,
            builder: (context, _) => _application(),
          );
  }

  Widget _application() => MaterialApp(
    title: settings?.locale.languageCode == 'en'
        ? 'Solar system'
        : 'Solaranlage',
    debugShowCheckedModeBanner: false,
    locale: settings?.locale ?? const Locale('de'),
    supportedLocales: const [Locale('de'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    darkTheme: ThemeData(
      colorSchemeSeed: Colors.teal,
      brightness: Brightness.dark,
    ),
    themeMode: settings?.theme ?? ThemeMode.system,
    home: _MonitorPage(
      read: read,
      discover: discover,
      archive: archive,
      settings: settings,
    ),
  );
}

class _MonitorPage extends StatefulWidget {
  const _MonitorPage({
    required this.read,
    required this.discover,
    this.archive,
    this.settings,
  });

  final InverterReader read;
  final InverterDiscovery discover;
  final EnergyArchive? archive;
  final AppSettings? settings;

  @override
  State<_MonitorPage> createState() => _MonitorPageState();
}

class _MonitorPageState extends State<_MonitorPage> {
  final _form = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _scroll = ScrollController();
  late final _monitor = Monitor(
    widget.read,
    discover: widget.discover,
    archive: widget.archive,
  );
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  bool _editing = false;
  bool _manual = false;
  bool _restoring = true;

  @override
  void initState() {
    super.initState();
    widget.settings?.addListener(_settingsChanged);
    unawaited(_restore());
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state == AppLifecycleState.resumed) {
          unawaited(_refresh());
          _startTimer();
        } else {
          _timer?.cancel();
        }
      },
    );
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) _startTimer();
  }

  Future<void> _restore() async {
    await _monitor.restoreSetup();
    if (!mounted) return;
    setState(() => _restoring = false);
    await _refresh();
  }

  void _openHistory(EnergySeries series) {
    final archive = widget.archive;
    if (archive == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => HistoryPage(
          archive: archive,
          serial: _monitor.serial ?? '',
          initialSeries: series,
          current: _monitor.reading,
          refresh: (serial) async {
            if (serial == _monitor.serial) await _refresh();
          },
        ),
      ),
    );
  }

  void _goHome() {
    if (_editing) setState(() => _editing = false);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(
      Duration(seconds: widget.settings?.interval ?? 30),
      (_) => unawaited(_refresh()),
    );
  }

  void _settingsChanged() {
    if (_timer?.isActive ?? false) _startTimer();
  }

  Future<void> _refresh() async {
    if (!_editing) await _monitor.refresh();
  }

  Future<void> _connect() async {
    if (_monitor.busy ||
        _monitor.searching ||
        !_form.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    if (await _monitor.connect(_address.text.trim()) && mounted) {
      _goHome();
    }
  }

  Future<void> _toggleManual() async {
    setState(() => _manual = !_manual);
    if (_manual) await _monitor.cancelSearch();
  }

  Future<void> _editAddress() async {
    if (_monitor.searching) await _monitor.cancelSearch();
    if (!mounted || _monitor.busy) return;
    _address.text = _monitor.address!;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _editing = true;
      _manual = true;
    });
  }

  Future<void> _connectCandidate(InverterCandidate candidate) async {
    if (await _monitor.connectCandidate(candidate) && mounted) {
      _goHome();
    }
  }

  @override
  void dispose() {
    widget.settings?.removeListener(_settingsChanged);
    _lifecycle.dispose();
    _timer?.cancel();
    _address.dispose();
    _scroll.dispose();
    _monitor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.tr('Startseite'),
          icon: const Icon(Icons.home_outlined),
          onPressed: _goHome,
        ),
        title: const AppText('Solaranlage'),
        actions: [
          if (widget.settings case final settings?)
            IconButton(
              tooltip: context.tr('Einstellungen'),
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => SettingsPage(
                    settings: settings,
                    archive: widget.archive,
                    monitor: _monitor,
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: widget.archive == null
          ? null
          : HistoryButton(onPressed: () => _openHistory(EnergySeries.solar)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListenableBuilder(
              listenable: _monitor,
              builder: (context, _) {
                if (_restoring) {
                  return const Center(child: CircularProgressIndicator());
                }
                final localizations = MaterialLocalizations.of(context);
                final setup = _editing || _monitor.address == null;
                final reading = _monitor.reading;
                final busy = _monitor.busy || _monitor.searching;
                final error = _monitor.error;
                final current = reading != null && error == null && !busy;

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (setup) ...[
                          AppText(
                            'Anlage einrichten',
                            style: text.headlineSmall,
                          ),
                          const SizedBox(height: 12),
                          AppText(
                            'Verbinden Sie das Handy mit Ihrem Heim-WLAN.',
                            style: text.bodyLarge,
                          ),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: busy ? null : () => _monitor.search(),
                            icon: const Icon(Icons.search),
                            label: const AppText('Wechselrichter suchen'),
                          ),
                          if (_monitor.address == null)
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (context) => const DemoPage(),
                                      ),
                                    ),
                              child: const AppText('Demo ansehen'),
                            ),
                          for (final candidate in _monitor.candidates)
                            OutlinedButton(
                              onPressed: _monitor.busy
                                  ? null
                                  : () => _connectCandidate(candidate),
                              child: AppText(
                                'Verbinden: ${candidate.serial} · ${candidate.address}',
                              ),
                            ),
                          TextButton(
                            onPressed: _monitor.busy ? null : _toggleManual,
                            child: AppText(
                              _manual
                                  ? 'Manuelle Eingabe ausblenden'
                                  : 'IP-Adresse eingeben',
                            ),
                          ),
                          if (_manual) ...[
                            const AppText(
                              'Die IP-Adresse des Wechselrichters finden Sie in der Geräteliste Ihres Routers.',
                            ),
                            Form(
                              key: _form,
                              child: Semantics(
                                label: context.tr(
                                  'IP-Adresse des Wechselrichters',
                                ),
                                child: TextFormField(
                                  controller: _address,
                                  enabled: !_monitor.busy,
                                  autocorrect: false,
                                  keyboardType: TextInputType.url,
                                  textInputAction: TextInputAction.done,
                                  decoration: InputDecoration(
                                    labelText: context.tr('IP-Adresse'),
                                    hintText: context.tr('z. B. 192.168.1.25'),
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (value) =>
                                      isLocalAddress(value?.trim() ?? '')
                                      ? null
                                      : context.tr(
                                          'Bitte eine IP-Adresse im Heimnetz eingeben.',
                                        ),
                                  onFieldSubmitted: (_) => _connect(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 56),
                              ),
                              onPressed: busy ? null : _connect,
                              child: const AppText('Verbinden und speichern'),
                            ),
                          ],
                          if (_monitor.address != null)
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () {
                                      setState(() => _editing = false);
                                      unawaited(_refresh());
                                    },
                              child: const AppText('Zurück zur Anlage'),
                            ),
                        ] else ...[
                          AppText(
                            reading == null
                                ? 'Noch kein Messwert'
                                : current
                                ? 'Aktuelle Leistung'
                                : 'Letzte bekannte Leistung',
                            style: text.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          EnergyFlowDiagram(
                            reading: reading?.energy,
                            live: current,
                            onSeries: widget.archive == null
                                ? null
                                : _openHistory,
                          ),
                          if (reading != null) ...[
                            const SizedBox(height: 16),
                            AppText(
                              'Leistung am Wechselrichter',
                              style: text.labelLarge,
                            ),
                            AppText(
                              '${context.number(reading.energy.inverterAcWatts)} W',
                              style: text.titleLarge,
                            ),
                            AppText(
                              'Zuletzt gelesen am ${localizations.formatShortDate(reading.time.toLocal())} '
                              'um ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(reading.time.toLocal()), alwaysUse24HourFormat: true)} Uhr',
                              style: text.bodyLarge,
                            ),
                            AppText(
                              'Gerätekennung: ${reading.energy.serial}',
                              style: text.bodySmall,
                            ),
                            LiveDetails(reading: reading.energy),
                          ],
                          const SizedBox(height: 24),
                        ],
                        if (_monitor.searching) ...[
                          const LinearProgressIndicator(),
                          TextButton(
                            onPressed: _monitor.cancelSearch,
                            child: const AppText('Suche abbrechen'),
                          ),
                        ],
                        if (_monitor.searchMessage case final message?)
                          AppText(message, style: text.bodyLarge),
                        if (_monitor.archiveError case final message?)
                          AppText(message, style: text.bodyLarge),
                        Semantics(
                          liveRegion: true,
                          child: AppText(
                            _monitor.searching
                                ? 'Wechselrichter wird im Heimnetz gesucht …'
                                : busy
                                ? 'Verbindung wird geprüft …'
                                : error ??
                                      (setup
                                          ? ''
                                          : 'Mit Ihrer Anlage verbunden'),
                            style: text.bodyLarge,
                          ),
                        ),
                        if (!setup) ...[
                          const SizedBox(height: 16),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 56),
                            ),
                            onPressed: busy ? null : _refresh,
                            child: AppText(
                              error == null
                                  ? 'Messwerte neu abrufen'
                                  : 'Verbindung erneut versuchen',
                            ),
                          ),
                          if (error != null)
                            OutlinedButton(
                              onPressed: busy
                                  ? null
                                  : () => _monitor.search(recover: true),
                              child: const AppText(
                                'Wechselrichter wiederfinden',
                              ),
                            ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _monitor.busy ? null : _editAddress,
                            child: const AppText(
                              'Wechselrichter-Adresse ändern',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
