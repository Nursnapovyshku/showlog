import 'show.dart';

/// One answer of the catalogue repository: a page of shows, whether the API
/// has more pages, and — only when it came from the offline file cache —
/// when that cache was written (R30).
class CataloguePage {
  const CataloguePage({
    required this.shows,
    this.hasMore = false,
    this.cachedAt,
  });

  final List<Show> shows;
  final bool hasMore;
  final DateTime? cachedAt;

  bool get isFromCache => cachedAt != null;

  /// "saved just now", "saved 5 min ago", "saved 3 h ago", "saved 2 days ago"
  /// — formatted without a package (defence task: cache age).
  static String ageLabel(DateTime? savedAt, DateTime now) {
    if (savedAt == null) return 'not saved';
    final age = now.difference(savedAt);
    if (age.inMinutes < 1) return 'saved just now';
    if (age.inHours < 1) return 'saved ${age.inMinutes} min ago';
    if (age.inDays < 1) return 'saved ${age.inHours} h ago';
    return age.inDays == 1 ? 'saved 1 day ago' : 'saved ${age.inDays} days ago';
  }
}
