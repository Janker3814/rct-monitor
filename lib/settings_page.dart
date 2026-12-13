import 'package:material_ui/material_ui.dart';

import 'ui_text.dart';

import 'app_settings.dart';
import 'archive_documents.dart';
import 'demo_page.dart';
import 'energy_archive.dart';
import 'home_button.dart';
import 'inverter_discovery.dart';
import 'monitor.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.settings,
    this.archive,
    this.monitor,
  });

  final AppSettings settings;
  final EnergyArchive? archive;
  final Monitor? monitor;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _busy = false;
  Future<int>? _count;
  Future<int>? _size;
  String? _connectingProfile;
  ({String serial, String message})? _profileError;

  @override
  void initState() {
    super.initState();
    _count = widget.archive?.count();
    _size = widget.archive?.sizeBytes();
  }

  Future<void> _selectProfile(
    Monitor monitor,
    InverterCandidate profile,
  ) async {
    setState(() {
      _connectingProfile = profile.serial;
      _profileError = null;
    });
    final connected = await monitor.connect(
      profile.address,
      expectedSerial: profile.serial,
    );
    if (!mounted) return;
    setState(() {
      _connectingProfile = null;
      if (monitor.error case final message? when !connected) {
        _profileError = (serial: profile.serial, message: message);
      }
    });
  }

  Future<void> _backup({required bool restore}) async {
    final archive = widget.archive;
    if (archive == null) return;
    setState(() => _busy = true);
    String? message;
    try {
      if (restore) {
        final contents = await openArchiveBackup();
        if (contents != null) {
          final imported = await archive.restoreBackup(contents);
          await widget.settings.update(imported.settings);
          _count = archive.count();
          _size = archive.sizeBytes();
          message = '${imported.added} Messungen wiederhergestellt.';
          try {
            await widget.monitor?.restoreProfiles(imported.settings['devices']);
          } on Exception {
            message =
                'Messungen wiederhergestellt. Geräteprofile konnten nicht gespeichert werden.';
          }
        }
      } else {
        final contents = await archive.createBackup(
          settings: {
            ...widget.settings.toJson(),
            if (widget.monitor case final monitor?)
              'devices': [
                for (final profile in monitor.profiles)
                  {'address': profile.address, 'serial': profile.serial},
              ],
          },
        );
        if (await saveArchiveDocument(
          'rct-monitor-backup.json',
          'application/json',
          contents,
        )) {
          message = 'Sicherung gespeichert.';
        }
      }
    } on Exception {
      message = restore
          ? 'Die Sicherung konnte nicht gelesen werden.'
          : 'Die Sicherung konnte nicht gespeichert werden.';
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        if (message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: AppText(message)));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.settings,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        leading: const HomeButton(),
        title: const AppText('Einstellungen'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (context) => const DemoPage()),
              ),
              icon: const Icon(Icons.play_arrow),
              label: const AppText('Demo ansehen'),
            ),
            const SizedBox(height: 12),
            const AppText('Aktualisierungsintervall'),
            DropdownButton<int>(
              value: widget.settings.interval,
              isExpanded: true,
              items: [
                for (final seconds in AppSettings.intervals)
                  DropdownMenuItem(
                    value: seconds,
                    child: AppText('$seconds s'),
                  ),
              ],
              onChanged: (value) => widget.settings.update({'interval': value}),
            ),
            const AppText('Darstellung'),
            DropdownButton<ThemeMode>(
              value: widget.settings.theme,
              isExpanded: true,
              items: [
                for (final (mode, label) in const [
                  (ThemeMode.system, 'System'),
                  (ThemeMode.light, 'Hell'),
                  (ThemeMode.dark, 'Dunkel'),
                ])
                  DropdownMenuItem(value: mode, child: AppText(label)),
              ],
              onChanged: (value) =>
                  widget.settings.update({'theme': value!.name}),
            ),
            const AppText('Sprache'),
            DropdownButton<String>(
              value: widget.settings.locale.languageCode,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'de', child: AppText('Deutsch')),
                DropdownMenuItem(value: 'en', child: AppText('English')),
              ],
              onChanged: (value) => widget.settings.update({'language': value}),
            ),
            if (widget.monitor case final monitor?)
              ListenableBuilder(
                listenable: monitor,
                builder: (context, _) => Column(
                  children: [
                    if (monitor.profiles.isNotEmpty)
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: const AppText('Gespeicherte Wechselrichter'),
                        children: [
                          for (final profile in monitor.profiles)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(profile.serial),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(profile.address),
                                  if (_connectingProfile == profile.serial)
                                    const AppText('Verbindung wird geprüft …'),
                                  if (_profileError case final error?
                                      when error.serial == profile.serial)
                                    AppText(error.message),
                                ],
                              ),
                              selected: profile.serial == monitor.serial,
                              trailing: profile.serial == monitor.serial
                                  ? const Icon(Icons.check)
                                  : const Icon(Icons.chevron_right),
                              onTap:
                                  monitor.busy ||
                                      monitor.searching ||
                                      profile.serial == monitor.serial
                                  ? null
                                  : () => _selectProfile(monitor, profile),
                            ),
                        ],
                      ),
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: const AppText('Verbindungsdiagnose'),
                      children: [
                        ListTile(
                          title: const AppText('IP-Adresse'),
                          subtitle: Text(monitor.address ?? '—'),
                        ),
                        ListTile(
                          title: const AppText('Seriennummer'),
                          subtitle: Text(monitor.serial ?? '—'),
                        ),
                        if (monitor.error case final error?) AppText(error),
                        if (monitor.archiveError case final error?)
                          AppText(error),
                        if (monitor.reading case final reading?) ...[
                          if (reading.energy.deviceName case final name?)
                            ListTile(
                              title: const AppText('Gerätename'),
                              subtitle: Text(name),
                            ),
                          if (reading.energy.firmwareVersion
                              case final version?)
                            ListTile(
                              title: const AppText('Firmware-Version'),
                              subtitle: Text(version),
                            ),
                          ListTile(
                            title: const AppText('Letzter erfolgreicher Abruf'),
                            subtitle: Text(context.readingTime(reading.time)),
                          ),
                        ],
                        TextButton(
                          onPressed:
                              monitor.address == null ||
                                  monitor.busy ||
                                  monitor.searching
                              ? null
                              : monitor.refresh,
                          child: const AppText('Verbindung prüfen'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            if (widget.archive != null) ...[
              const Divider(),
              FutureBuilder<int>(
                future: _count,
                builder: (context, snapshot) => AppText(
                  '${snapshot.data == null ? '—' : context.number(snapshot.data!)} lokale Messungen',
                ),
              ),
              FutureBuilder<int>(
                future: _size,
                builder: (context, snapshot) => AppText(
                  'Archivgröße: ${snapshot.data == null ? '—' : '${context.number((snapshot.data! / 1024).ceil())} KiB'}',
                ),
              ),
              TextButton(
                onPressed: _busy ? null : () => _backup(restore: false),
                child: const AppText('Sicherung erstellen'),
              ),
              TextButton(
                onPressed: _busy ? null : () => _backup(restore: true),
                child: const AppText('Sicherung wiederherstellen'),
              ),
              if (_busy) const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
    ),
  );
}
