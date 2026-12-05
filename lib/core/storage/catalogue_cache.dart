import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../api/json_fields.dart';

class CatalogueCache {
  CatalogueCache({this.directory = getApplicationDocumentsDirectory});

  final Future<Directory> Function() directory;
  static const _capacity = 8;
  Future<void> _writes = Future<void>.value();

  Future<Json?> read(String query) async {
    await _writes;
    try {
      return (await _entries(await _file()))[query] as Json?;
    } on FileSystemException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> write(String query, Json response) {
    // Two place lookups can finish together. Serialize the read/modify/write.
    _writes = _writes.then((_) => _writeEntry(query, response));
    return _writes;
  }

  Future<void> _writeEntry(String query, Json response) async {
    try {
      final file = await _file();
      final entries = await _entries(file);
      entries.remove(query);
      entries[query] = response;
      while (entries.length > _capacity) {
        entries.remove(entries.keys.first);
      }
      final pending = File('${file.path}.pending');
      await pending.writeAsString(
        jsonEncode({'entries': entries}),
        flush: true,
      );
      await pending.rename(file.path);
    } on FileSystemException catch (error) {
      if (kDebugMode) {
        log('Could not write catalogue cache', name: 'storage', error: error);
      }
    }
  }

  Future<Json> _entries(File file) async {
    try {
      final decoded = jsonDecode(await file.readAsString()) as Json;
      if (decoded['entries'] case final Json entries) return entries;
      if (decoded['query'] case final String query) {
        return {query: decoded['response']};
      }
      return {};
    } on FileSystemException {
      return {};
    } on FormatException {
      return {};
    } on TypeError {
      return {};
    }
  }

  Future<File> _file() async =>
      File('${(await directory()).path}/birge-commute-catalogue.json');
}
