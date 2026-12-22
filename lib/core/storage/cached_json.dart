/// What [FileCache.read] returns: the saved JSON and when it was written.
class CachedJson {
  const CachedJson({required this.savedAt, required this.data});

  final DateTime savedAt;
  final Map<String, dynamic> data;
}
