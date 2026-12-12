import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'monitor.dart';
import 'rct_client.dart';

void main() => runApp(const RctMonitorApp());

class RctMonitorApp extends StatelessWidget {
  const RctMonitorApp({super.key, this.read = readInverter});

  final InverterReader read;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Solaranlage',
    debugShowCheckedModeBanner: false,
    locale: const Locale('de'),
    supportedLocales: const [Locale('de')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    darkTheme: ThemeData(
      colorSchemeSeed: Colors.teal,
      brightness: Brightness.dark,
    ),
    home: _MonitorPage(read: read),
  );
}

class _MonitorPage extends StatefulWidget {
  const _MonitorPage({required this.read});

  final InverterReader read;

  @override
  State<_MonitorPage> createState() => _MonitorPageState();
}

class _MonitorPageState extends State<_MonitorPage> {
  static const _interval = Duration(seconds: 30);
  final _form = GlobalKey<FormState>();
  final _address = TextEditingController();
  late final _monitor = Monitor(widget.read);
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_monitor.restore());
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state == AppLifecycleState.resumed) {
          _refresh();
          _startTimer();
        } else {
          _timer?.cancel();
        }
      },
    );
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_interval, (_) => _refresh());
  }

  void _refresh() {
    if (!_editing) unawaited(_monitor.refresh());
  }

  Future<void> _connect() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    if (await _monitor.connect(_address.text.trim()) && mounted) {
      setState(() => _editing = false);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _timer?.cancel();
    _address.dispose();
    _monitor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Solaranlage')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListenableBuilder(
              listenable: _monitor,
              builder: (context, _) {
                final localizations = MaterialLocalizations.of(context);
                final setup = _editing || _monitor.address == null;
                final reading = _monitor.reading;
                final busy = _monitor.busy;
                final error = _monitor.error;
                final current = reading != null && error == null && !busy;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (setup) ...[
                        Text('Anlage einrichten', style: text.headlineSmall),
                        const SizedBox(height: 12),
                        Text(
                          'Verbinden Sie das Handy mit dem Heim-WLAN. Geben Sie '
                          'dann die IP-Adresse des Wechselrichters aus der '
                          'Geräteliste Ihres Routers ein.',
                          style: text.bodyLarge,
                        ),
                        const SizedBox(height: 24),
                        Form(
                          key: _form,
                          child: Semantics(
                            label: 'IP-Adresse des Wechselrichters',
                            child: TextFormField(
                              controller: _address,
                              enabled: !busy,
                              autocorrect: false,
                              keyboardType: TextInputType.url,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                labelText: 'IP-Adresse',
                                hintText: 'z. B. 192.168.1.25',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) =>
                                  isLocalAddress(value?.trim() ?? '')
                                  ? null
                                  : 'Bitte eine IP-Adresse im Heimnetz eingeben.',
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
                          child: const Text('Verbinden und speichern'),
                        ),
                        if (_monitor.address != null)
                          TextButton(
                            onPressed: busy
                                ? null
                                : () {
                                    setState(() => _editing = false);
                                    _refresh();
                                  },
                            child: const Text('Zurück zur Anlage'),
                          ),
                      ] else ...[
                        if (reading == null)
                          Text('Noch kein Messwert', style: text.titleLarge)
                        else ...[
                          Text(
                            current
                                ? 'Aktuelle Leistung'
                                : 'Letzte bekannte Leistung',
                            style: text.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${reading.watts.round()} W',
                            style: text.displayMedium,
                          ),
                          Text(
                            'Zuletzt gelesen am ${localizations.formatShortDate(reading.time)} '
                            'um ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(reading.time), alwaysUse24HourFormat: true)} Uhr',
                            style: text.bodyLarge,
                          ),
                        ],
                        const SizedBox(height: 24),
                      ],
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          busy
                              ? 'Verbindung wird geprüft …'
                              : error ??
                                    (setup ? '' : 'Mit Ihrer Anlage verbunden'),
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
                          child: Text(
                            error == null
                                ? 'Aktualisieren'
                                : 'Erneut versuchen',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: busy
                              ? null
                              : () {
                                  _address.text = _monitor.address!;
                                  setState(() => _editing = true);
                                },
                          child: const Text('Verbindung einstellen'),
                        ),
                      ],
                    ],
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
