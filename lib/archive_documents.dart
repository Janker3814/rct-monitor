import 'package:flutter/services.dart';

const _documents = MethodChannel('rct_monitor/documents');

Future<bool> saveArchiveDocument(
  String name,
  String mime,
  String contents,
) async =>
    await _documents.invokeMethod<String>('save', {
      'name': name,
      'mime': mime,
      'contents': contents,
    }) ==
    'saved';

Future<String?> openArchiveBackup() => _documents.invokeMethod<String>('open');
