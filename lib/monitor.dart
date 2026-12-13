import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'energy_reading.dart';
import 'energy_archive.dart';
import 'inverter_discovery.dart';

typedef InverterReader = Future<EnergyReading> Function(String address);

class Monitor extends ChangeNotifier {
  Monitor(this._read, {this._discover = discoverInverters, this.archive});

  static const _preference = 'inverter';
  final InverterReader _read;
  final InverterDiscovery _discover;
  final EnergyArchive? archive;
  InverterCandidate? _device;
  final Map<String, InverterCandidate> _profiles = {};
  StreamSubscription<InverterCandidate>? _search;
  Completer<void>? _connectionFinished;
  bool _cancelled = false;
  bool searching = false;
  String? searchMessage;
  List<InverterCandidate> candidates = [];
  EnergySample? reading;
  String? archiveError;
  String? error;
  bool busy = true;
  bool _disposed = false;

  String? get address => _device?.address;
  String? get serial => _device?.serial;
  List<InverterCandidate> get profiles => List.unmodifiable(_profiles.values);

  Future<void> restore() async {
    await restoreSetup();
    await refresh();
  }

  Future<void> restoreSetup() async {
    try {
      final settings = await SharedPreferences.getInstance();
      if (_disposed) return;
      final saved = settings.getStringList(_preference);
      if (saved != null) {
        for (var index = 0; index + 1 < saved.length; index += 2) {
          final candidate = _profile(saved[index], saved[index + 1]);
          if (candidate == null) continue;
          if (index == 0) _device = candidate;
          _profiles.putIfAbsent(candidate.serial, () => candidate);
        }
      }
      if (_device case final device?) {
        try {
          final previous = await archive?.latest(device.serial);
          if (_disposed) return;
          reading = previous;
        } on Exception {
          archiveError =
              'Der letzte gespeicherte Messwert konnte nicht geladen werden.';
        }
      }
    } on Exception {
      error = 'Die gespeicherte Einrichtung konnte nicht geladen werden.';
    }
    busy = false;
    _notify();
  }

  Future<bool> connect(String address, {String? expectedSerial}) =>
      _update(address, save: true, expectedSerial: expectedSerial);

  static InverterCandidate? _profile(Object? address, Object? serial) =>
      address is String &&
          isLocalAddress(address) &&
          serial is String &&
          serial.isNotEmpty
      ? (address: address, serial: serial)
      : null;

  Future<bool> _saveProfiles(
    InverterCandidate? active,
    Map<String, InverterCandidate> profiles,
  ) async {
    final settings = await SharedPreferences.getInstance();
    if (_disposed) return false;
    if (!await settings.setStringList(_preference, [
      active?.address ?? '',
      active?.serial ?? '',
      for (final profile in profiles.values)
        if (profile.serial != active?.serial) ...[
          profile.address,
          profile.serial,
        ],
    ])) {
      return false;
    }
    _device = active;
    _profiles
      ..clear()
      ..addAll(profiles);
    return true;
  }

  Future<void> restoreProfiles(Object? data) async {
    if (data is! List || data.isEmpty) return;
    while (_connectionFinished != null) {
      await _connectionFinished!.future;
    }
    if (busy || searching || _disposed) {
      throw Exception('The monitor is busy');
    }
    final restored = {..._profiles};
    for (final item in data) {
      if (item is! Map) continue;
      if (_profile(item['address'], item['serial']) case final candidate?) {
        restored.putIfAbsent(candidate.serial, () => candidate);
      }
    }
    busy = true;
    _notify();
    try {
      if (!await _saveProfiles(_device, restored)) {
        throw Exception('Device profiles could not be saved');
      }
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> refresh() async {
    final device = _device;
    if (device != null) await _update(device.address);
  }

  void search({bool recover = false}) {
    if (busy || searching || _disposed) return;
    final serial = recover ? _device?.serial : null;
    searching = true;
    _cancelled = false;
    candidates = [];
    searchMessage = null;
    _notify();
    _search = _discover(() => _cancelled || _disposed).listen(
      (candidate) {
        if (_cancelled || _disposed) return;
        if (recover) {
          if (candidate.serial == serial) unawaited(_recover(candidate));
        } else {
          candidates = [...candidates, candidate];
          _notify();
        }
      },
      onError: (Object error) {
        _finishSearch(
          error is FormatException
              ? error.message
              : 'Die Suche im Heimnetz war nicht möglich.',
        );
      },
      onDone: () => _finishSearch(
        candidates.isEmpty ? 'Kein passender Wechselrichter gefunden.' : null,
      ),
      cancelOnError: true,
    );
  }

  void _finishSearch(String? message) {
    _search = null;
    searching = false;
    searchMessage = message;
    _notify();
  }

  Future<void> cancelSearch() async {
    final search = _search;
    if (search == null) return;
    _cancelled = true;
    await search.cancel();
    if (identical(search, _search)) _finishSearch(null);
  }

  Future<bool> connectCandidate(InverterCandidate candidate) async {
    await cancelSearch();
    return connect(candidate.address, expectedSerial: candidate.serial);
  }

  Future<void> _recover(InverterCandidate candidate) async {
    await connectCandidate(candidate);
  }

  Future<bool> _update(
    String address, {
    bool save = false,
    String? expectedSerial,
  }) async {
    if (busy || searching || _disposed || !isLocalAddress(address)) {
      return false;
    }
    final finished = Completer<void>();
    _connectionFinished = finished;
    busy = true;
    _notify();

    try {
      final result = await _read(address);
      if (_disposed) return false;
      final requiredSerial = save ? expectedSerial : _device?.serial;
      if (requiredSerial != null && result.serial != requiredSerial) {
        error =
            'Hier antwortet ein anderer Wechselrichter. '
            'Bitte prüfen Sie die Adresse unter „Wechselrichter-Adresse ändern“.';
        return false;
      }
      if (save) {
        final device = (address: address, serial: result.serial);
        if (!await _saveProfiles(device, {
          ..._profiles,
          device.serial: device,
        })) {
          error = 'Die Einrichtung konnte nicht gespeichert werden.';
          return false;
        }
      }
      final sample = (energy: result, time: DateTime.now());
      reading = sample;
      error = null;
      try {
        await archive?.record(sample);
        archiveError = null;
      } on Exception {
        archiveError =
            'Der Messwert konnte nicht im Archiv gespeichert werden.';
      }
      return true;
    } on SocketException {
      error =
          'Keine Verbindung zur Anlage. Prüfen Sie das Heim-WLAN '
          'und die Adresse des Wechselrichters.';
    } on TimeoutException {
      error =
          'Der Wechselrichter antwortet nicht. Prüfen Sie, ob er '
          'erreichbar ist, und versuchen Sie es erneut.';
    } on FormatException {
      error =
          'Die Anlage sendet keine lesbaren Messwerte. '
          'Bitte prüfen Sie, ob die Adresse zum RCT-Wechselrichter gehört.';
    } on Exception {
      error = 'Die Daten konnten nicht abgerufen werden.';
    } finally {
      busy = false;
      _connectionFinished = null;
      finished.complete();
      _notify();
    }
    return false;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_search?.cancel());
    super.dispose();
  }
}
