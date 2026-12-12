import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef InverterReader =
    Future<({String serial, double inverterAcWatts})> Function(String address);

class Monitor extends ChangeNotifier {
  Monitor(this._read);

  static const _preference = 'inverter';
  final InverterReader _read;
  ({String address, String serial})? _device;
  ({double watts, DateTime time})? reading;
  String? error;
  bool busy = true;
  bool _disposed = false;

  String? get address => _device?.address;

  Future<void> restore() async {
    try {
      final settings = await SharedPreferences.getInstance();
      if (_disposed) return;
      final saved = settings.getStringList(_preference);
      if (saved != null && saved.length == 2 && isLocalAddress(saved[0])) {
        _device = (address: saved[0], serial: saved[1]);
      }
    } on Exception {
      error = 'Die gespeicherte Einrichtung konnte nicht geladen werden.';
    }
    busy = false;
    if (_device != null) {
      await refresh();
    } else {
      _notify();
    }
  }

  Future<bool> connect(String address) => _update(address, save: true);

  Future<void> refresh() async {
    final device = _device;
    if (device != null) await _update(device.address);
  }

  Future<bool> _update(String address, {bool save = false}) async {
    if (busy || _disposed || !isLocalAddress(address)) return false;
    busy = true;
    _notify();

    try {
      final result = await _read(address);
      if (_disposed) return false;
      if (!save && result.serial != _device?.serial) {
        error =
            'Hier antwortet ein anderer Wechselrichter. '
            'Bitte prüfen Sie die Adresse unter „Verbindung einstellen“.';
        return false;
      }
      if (save) {
        final settings = await SharedPreferences.getInstance();
        if (_disposed) return false;
        if (!await settings.setStringList(_preference, [
          address,
          result.serial,
        ])) {
          error = 'Die Einrichtung konnte nicht gespeichert werden.';
          return false;
        }
        _device = (address: address, serial: result.serial);
      }
      reading = (watts: result.inverterAcWatts, time: DateTime.now());
      error = null;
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
    super.dispose();
  }
}

bool isLocalAddress(String address) {
  final bytes = InternetAddress.tryParse(address)?.rawAddress;
  if (bytes == null || bytes.length != 4) return false;
  return bytes[0] == 10 ||
      (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) ||
      (bytes[0] == 192 && bytes[1] == 168);
}
