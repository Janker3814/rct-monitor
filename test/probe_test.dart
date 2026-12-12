import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:rct_monitor/rct_client.dart';

List<int> hex(String value) => [
  for (var index = 0; index < value.length; index += 2)
    int.parse(value.substring(index, index + 2), radix: 16),
];

void main() {
  test('reads split RCT frames and rejects an invalid checksum', checkProbe);
}

Future<void> checkProbe() async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final fixture = server.first.then((socket) async {
    final requests = StreamIterator(socket.expand((chunk) => chunk));
    Future<void> expectRequest(String reference) async {
      for (final byte in hex(reference)) {
        if (!await requests.moveNext() || requests.current != byte) {
          throw StateError('Expected READ frame $reference');
        }
      }
    }

    try {
      // Wire vectors generated with python-rctclient. Send a bad CRC before
      // the good response, and split the good response on an escape byte.
      await expectRequest('2b01047924abd9b262');
      socket.add(hex('2b05097924abd9422d2b2d2d5a0057db'));
      socket.add(hex('2b05097924abd9412d'));
      await socket.flush();
      socket.add(hex('2b2d2d5a0057db'));
      await expectRequest('2b01044e49aec53ad4');
      socket.add(hex('2b05084e49aec54402d0003a19'));
      await socket.flush();
    } finally {
      socket.destroy();
      await requests.cancel();
    }
  });

  try {
    await Future.wait([
      fixture,
      readInverter('127.0.0.1', port: server.port).then((result) {
        if (result.serial != 'A+-Z' || result.inverterAcWatts != 523.25) {
          throw StateError('Unexpected inverter reading: $result');
        }
      }),
    ], eagerError: true).timeout(const Duration(seconds: 5));
    stdout.writeln('RCT probe test passed');
  } finally {
    await server.close();
  }
}
