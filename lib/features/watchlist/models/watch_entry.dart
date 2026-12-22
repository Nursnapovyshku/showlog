import '../../../core/api/json_read.dart';
import 'watch_status.dart';

/// One show in the user's watchlist — a MockAPI record (nine fields).
/// Immutable; fromJson / toJson round-trip (R13).
class WatchEntry {
  const WatchEntry({
    this.id = '',
    required this.showId,
    required this.showName,
    required this.status,
    required this.episodesWatched,
    required this.totalEpisodes,
    required this.startedOn,
    this.rating,
    this.note,
  });

  factory WatchEntry.fromJson(Map<String, dynamic> json) => WatchEntry(
    id: JsonRead.string(json, 'id'),
    showId: JsonRead.integer(json, 'showId'),
    showName: JsonRead.string(json, 'showName'),
    status: WatchStatus.fromJson(json['status']),
    episodesWatched: JsonRead.integer(json, 'episodesWatched'),
    totalEpisodes: JsonRead.integer(json, 'totalEpisodes'),
    rating: JsonRead.optInt(json, 'rating'),
    startedOn: JsonRead.date(json, 'startedOn'),
    note: JsonRead.optString(json, 'note'),
  );

  /// '' until the server has assigned one.
  final String id;

  /// The TVmaze id — the link to the catalogue (F5).
  final int showId;

  /// Saved too, so a row has a title even when TVmaze is unreachable.
  final String showName;
  final WatchStatus status;
  final int episodesWatched;
  final int totalEpisodes;

  /// 1–10, or null when not rated yet.
  final int? rating;
  final DateTime startedOn;
  final String? note;

  bool get isNew => id.isEmpty;

  /// 0.0 – 1.0 — derived here, never computed in build (R16).
  double get progress => totalEpisodes <= 0
      ? 0
      : (episodesWatched / totalEpisodes).clamp(0, 1).toDouble();

  int get episodesLeft =>
      (totalEpisodes - episodesWatched).clamp(0, totalEpisodes);

  /// "12 / 24 episodes (50%)".
  String get progressLabel =>
      '$episodesWatched / $totalEpisodes episodes '
      '(${(progress * 100).round()}%)';

  Map<String, dynamic> toJson() => {
    'id': id,
    'showId': showId,
    'showName': showName,
    'status': status.json,
    'episodesWatched': episodesWatched,
    'totalEpisodes': totalEpisodes,
    'rating': rating,
    'startedOn': startedOn.toIso8601String(),
    'note': note,
  };

  WatchEntry copyWith({
    String? id,
    WatchStatus? status,
    int? episodesWatched,
    int? totalEpisodes,
    DateTime? startedOn,
  }) => WatchEntry(
    id: id ?? this.id,
    showId: showId,
    showName: showName,
    status: status ?? this.status,
    episodesWatched: episodesWatched ?? this.episodesWatched,
    totalEpisodes: totalEpisodes ?? this.totalEpisodes,
    rating: rating,
    startedOn: startedOn ?? this.startedOn,
    note: note,
  );
}
