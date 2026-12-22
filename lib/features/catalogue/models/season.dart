import '../../../core/api/json_read.dart';

/// One season from `GET /shows/{id}?embed=seasons`.
class Season {
  const Season({required this.number, this.episodeOrder, this.premiereDate});

  factory Season.fromJson(Map<String, dynamic> json) => Season(
    number: JsonRead.integer(json, 'number'),
    // null when TVmaze does not know the episode count yet.
    episodeOrder: JsonRead.optInt(json, 'episodeOrder'),
    premiereDate: JsonRead.optDate(json, 'premiereDate'),
  );

  final int number;
  final int? episodeOrder;
  final DateTime? premiereDate;

  Map<String, dynamic> toJson() => {
    'number': number,
    'episodeOrder': episodeOrder,
    'premiereDate': premiereDate == null ? null : _day(premiereDate),
  };

  /// "Season 2 · 22 episodes · 2006".
  String get label {
    final parts = ['Season $number'];
    if (episodeOrder != null) parts.add('$episodeOrder episodes');
    final premiere = premiereDate;
    if (premiere != null) parts.add('${premiere.year}');
    return parts.join(' · ');
  }

  static String? _day(DateTime? d) =>
      d?.toIso8601String().substring(0, 10); // TVmaze sends yyyy-MM-dd
}
