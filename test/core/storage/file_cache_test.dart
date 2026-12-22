import 'dart:io';

import 'package:showlog/core/storage/file_cache.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('showlog_cache'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('writes JSON with a timestamp and reads both back', () async {
    final cache = FileCache(directory: () async => dir);
    final savedAt = DateTime(2026, 12, 1, 10, 30);
    await cache.write('c.json', {'docs': []}, now: savedAt);

    final read = await cache.read('c.json');
    expect(read?.savedAt, savedAt);
    expect(read?.data, {'docs': []});
  });

  test('no file or a corrupt file → null, never a crash', () async {
    final cache = FileCache(directory: () async => dir);
    expect(await cache.read('missing.json'), isNull);
    File('${dir.path}/bad.json').writeAsStringSync('{not json');
    expect(await cache.read('bad.json'), isNull);
  });
}
