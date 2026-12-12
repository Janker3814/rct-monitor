import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const _timeout = Duration(seconds: 3);
const _start = 0x2b;
const _escape = 0x2d;
const _serialOid = 0x7924abd9;
const _powerOid = 0x4e49aec5;

Future<({String serial, double inverterAcWatts})> readInverter(
  String host, {
  int port = 8899,
}) async {
  final socket = await Socket.connect(host, port, timeout: _timeout);
  final parser = _ShortResponses();
  final responses = StreamIterator(socket.expand(parser.add));

  Future<ByteData> read(int oid) async {
    socket.add(_readRequest(oid));
    while (await responses.moveNext()) {
      final response = responses.current;
      if (response.getUint32(2) == oid) {
        return ByteData.sublistView(response, 6, response.lengthInBytes - 2);
      }
    }
    throw const FormatException('Connection closed before the RCT response');
  }

  try {
    final serialData = await read(_serialOid).timeout(_timeout);
    final bytes = Uint8List.sublistView(serialData);
    final serial = utf8
        .decode(bytes.takeWhile((byte) => byte != 0).toList())
        .trim();
    if (serial.isEmpty) throw const FormatException('Empty serial number');

    final powerData = await read(_powerOid).timeout(_timeout);
    if (powerData.lengthInBytes != 4) {
      throw const FormatException('Expected one float32 for inverter AC power');
    }
    final watts = powerData.getFloat32(0);
    if (!watts.isFinite) {
      throw const FormatException('Invalid inverter AC power');
    }
    return (serial: serial, inverterAcWatts: watts);
  } finally {
    socket.destroy();
    await responses.cancel();
  }
}

List<int> _readRequest(int oid) {
  final body = ByteData(8)
    ..setUint8(0, 0x01)
    ..setUint8(1, 4)
    ..setUint32(2, oid);
  body.setUint16(6, _crc(body, 6));
  return [
    _start,
    for (final byte in Uint8List.sublistView(body)) ...[
      if (byte == _start || byte == _escape) _escape,
      byte,
    ],
  ];
}

int _crc(ByteData data, int length) {
  var crc = 0xffff;
  for (var index = 0; index < length + length % 2; index++) {
    final byte = index < length ? data.getUint8(index) : 0;
    crc ^= byte << 8;
    for (var bit = 0; bit < 8; bit++) {
      final polynomial = (crc & 0x8000) != 0 ? 0x1021 : 0;
      crc = ((crc << 1) ^ polynomial) & 0xffff;
    }
  }
  return crc;
}

// ponytail: Only standard short responses are needed for these live reads.
// Add long responses when implementing the logger query.
class _ShortResponses {
  final _body = <int>[];
  bool _active = false;
  bool _escaped = false;

  Iterable<ByteData> add(Uint8List chunk) sync* {
    for (final byte in chunk) {
      if (!_escaped && byte == _start) {
        _body.clear();
        _active = true;
        continue;
      }
      if (!_active) continue;
      if (!_escaped && byte == _escape) {
        _escaped = true;
        continue;
      }
      _escaped = false;
      _body.add(byte);
      if (_body.first != 0x05) {
        _active = false;
        continue;
      }
      if (_body.length < 2 || _body.length < _body[1] + 4) continue;
      _active = false;
      if (_body[1] < 4) continue;
      final frame = ByteData.sublistView(Uint8List.fromList(_body));
      final crcOffset = frame.lengthInBytes - 2;
      if (_crc(frame, crcOffset) == frame.getUint16(crcOffset)) yield frame;
    }
  }
}
