import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import 'rct_client.dart';

typedef InverterCandidate = ({String address, String serial});
typedef InverterDiscovery =
    Stream<InverterCandidate> Function(bool Function() cancelled);

Future<String?> _lanAddress() =>
    const MethodChannel('rct_monitor/lan').invokeMethod<String>('localAddress');

Stream<InverterCandidate> discoverInverters(
  bool Function() cancelled, {
  Future<String?> Function() localAddress = _lanAddress,
  Future<String> Function(String) identify = readInverterIdentity,
}) async* {
  final local = await localAddress();
  if (local == null || !isLocalAddress(local)) {
    throw const FormatException('Kein privates /24-Heimnetz verfügbar.');
  }
  final octets = InternetAddress(local).rawAddress;
  final prefix = octets.take(3).join('.');

  for (var host = 1; host < 255 && !cancelled(); host++) {
    if (host == octets.last) continue;
    final address = '$prefix.$host';
    try {
      final serial = await identify(address);
      if (!cancelled()) yield (address: address, serial: serial);
    } on SocketException {
      continue;
    } on TimeoutException {
      continue;
    } on FormatException {
      continue;
    }
  }
}

bool isLocalAddress(String address) {
  final bytes = InternetAddress.tryParse(address)?.rawAddress;
  if (bytes == null || bytes.length != 4) return false;
  return bytes[0] == 10 ||
      (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) ||
      (bytes[0] == 192 && bytes[1] == 168);
}
