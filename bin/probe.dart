import 'dart:convert';
import 'dart:io';

import 'package:rct_monitor/rct_client.dart';

Future<void> main(List<String> args) async {
  final port = args.length == 2 ? int.tryParse(args[1]) : 8899;
  if (args.isEmpty ||
      args.length > 2 ||
      port == null ||
      port < 1 ||
      port > 65535) {
    stderr.writeln(
      'Usage: dart run bin/probe.dart <own-device-or-simulator> [port]',
    );
    exitCode = 64;
    return;
  }

  try {
    final result = await readInverter(args.first, port: port);
    stdout.writeln(
      jsonEncode({
        'serial': result.serial,
        'inverterAcWatts': result.inverterAcWatts,
      }),
    );
  } on Exception catch (error) {
    stderr.writeln(error);
    exitCode = 1;
  }
}
