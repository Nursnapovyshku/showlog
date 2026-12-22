import '../../../core/api/json_read.dart';
import 'season.dart';
import 'show.dart';

/// `GET /shows/{id}?embed=seasons`: the show plus its seasons, which TVmaze
/// puts under `_embedded.seasons`.
class ShowDetails {
  const ShowDetails({required this.show, this.seasons = const []});

  factory ShowDetails.fromJson(Map<String, dynamic> json) {
    final embedded = JsonRead.optMap(json, '_embedded');
    final seasons = embedded == null
        ? const <Map<String, dynamic>>[]
        : JsonRead.mapList(embedded, 'seasons');
    return ShowDetails(
      show: Show.fromJson(json),
      seasons: List.unmodifiable(seasons.map(Season.fromJson)),
    );
  }

  final Show show;
  final List<Season> seasons;

  /// Sum of the known episode counts; null when no season has one.
  /// Prefills "Total episodes" in the watchlist form (R16).
  int? get totalEpisodes {
    final known = seasons.map((s) => s.episodeOrder).whereType<int>();
    if (known.isEmpty) return null;
    return known.fold<int>(0, (sum, n) => sum + n);
  }
}
