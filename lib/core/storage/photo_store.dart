import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Copies a picked photo out of the picker's temporary location into the
/// application documents directory, so it survives a restart (R32).
class PhotoStore {
  const PhotoStore();

  Future<String> savePermanent(String pickedPath) async {
    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final target = '${dir.path}${Platform.pathSeparator}profile_$stamp.jpg';
    final saved = await File(pickedPath).copy(target);
    return saved.path;
  }
}
