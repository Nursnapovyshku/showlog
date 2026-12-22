import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'cached_json.dart';

/// A JSON file in the application documents directory (R30) —
/// never the temporary directory, which the OS may clear (R32).
/// The timestamp is written with the data and parsed back.
class FileCache {
  FileCache({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directory;

  Future<void> write(
    String name,
    Map<String, dynamic> data, {
    DateTime? now,
  }) async {
    final file = await _file(name);
    final payload = {
      'savedAt': (now ?? DateTime.now()).toIso8601String(),
      'data': data,
    };
    await file.writeAsString(jsonEncode(payload), flush: true);
  }

  /// Returns null when there is no file or it cannot be parsed.
  Future<CachedJson?> read(String name) async {
    final file = await _file(name);
    if (!file.existsSync()) return null;
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return null;
      final savedAt = DateTime.tryParse('${decoded['savedAt']}');
      final data = decoded['data'];
      if (savedAt == null || data is! Map<String, dynamic>) return null;
      return CachedJson(savedAt: savedAt, data: data);
    } on FormatException catch (e) {
      log('cache $name is corrupt: ${e.message}', name: 'cache');
      return null;
    }
  }

  Future<File> _file(String name) async {
    final dir = await _directory();
    return File('${dir.path}${Platform.pathSeparator}$name');
  }
}
