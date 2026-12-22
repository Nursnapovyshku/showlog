import '../../catalogue/models/show.dart';
import 'watch_entry.dart';

/// A watchlist row: the user's entry (MockAPI) with the TVmaze show inside
/// it (F5). The join lives in the model so it is unit-tested.
class ShowWithEntry {
  const ShowWithEntry({required this.entry, this.show});

  final WatchEntry entry;

  /// null when TVmaze could not be reached or no longer has the show.
  final Show? show;

  String get title => show?.name ?? entry.showName;
  String? get imageUrl => show?.imageUrl;
  List<String> get genres => show?.genres ?? const [];

  /// Every entry, in the server's order, with its show when there is one.
  static List<ShowWithEntry> join(List<WatchEntry> entries, List<Show> shows) {
    final byId = {for (final show in shows) show.id: show};
    return List.unmodifiable(
      entries.map((e) => ShowWithEntry(entry: e, show: byId[e.showId])),
    );
  }

  ShowWithEntry copyWith({WatchEntry? entry, Show? show}) =>
      ShowWithEntry(entry: entry ?? this.entry, show: show ?? this.show);
}
