import '../../../core/api/json_read.dart';
import 'network.dart';

/// A TV show from TVmaze — the catalogue item. Immutable, round-trips
/// through fromJson / toJson (the file cache relies on it), and parses its
/// nested objects (`network`, `image`, `rating`) without a single `!` (R13, R14).
class Show {
  const Show({
    required this.id,
    required this.name,
    this.genres = const [],
    this.status,
    this.premiered,
    this.rating,
    this.imageUrl,
    this.summary,
    this.network,
    this.officialSite,
    this.language,
  });

  factory Show.fromJson(Map<String, dynamic> json) {
    final image = JsonRead.optMap(json, 'image');
    final rating = JsonRead.optMap(json, 'rating');
    final network = JsonRead.optMap(json, 'network');
    return Show(
      id: JsonRead.integer(json, 'id'),
      name: JsonRead.string(json, 'name'),
      genres: JsonRead.stringList(json, 'genres'),
      status: JsonRead.optString(json, 'status'),
      premiered: JsonRead.optDate(json, 'premiered'),
      rating: rating == null ? null : JsonRead.optDouble(rating, 'average'),
      imageUrl: image == null ? null : JsonRead.optString(image, 'medium'),
      summary: JsonRead.optString(json, 'summary'),
      network: network == null ? null : Network.fromJson(network),
      officialSite: JsonRead.optString(json, 'officialSite'),
      language: JsonRead.optString(json, 'language'),
    );
  }

  final int id;
  final String name;
  final List<String> genres;

  /// "Running", "Ended", "To Be Determined"…
  final String? status;
  final DateTime? premiered;

  /// Average rating 0–10; null when nobody has rated the show yet.
  final double? rating;
  final String? imageUrl;

  /// HTML from TVmaze, e.g. `<p><b>The Office</b> is …</p>`.
  final String? summary;
  final Network? network;
  final String? officialSite;
  final String? language;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'genres': genres,
    'status': status,
    'premiered': premiered?.toIso8601String().substring(0, 10),
    'rating': {'average': rating},
    'image': imageUrl == null ? null : {'medium': imageUrl},
    'summary': summary,
    'network': network?.toJson(),
    'officialSite': officialSite,
    'language': language,
  };

  Show copyWith({String? name, double? rating, String? status}) => Show(
    id: id,
    name: name ?? this.name,
    genres: genres,
    status: status ?? this.status,
    premiered: premiered,
    rating: rating ?? this.rating,
    imageUrl: imageUrl,
    summary: summary,
    network: network,
    officialSite: officialSite,
    language: language,
  );

  /// The summary without HTML tags and entities — derived in the model,
  /// never in build() (R16).
  String get plainSummary {
    final raw = summary;
    if (raw == null) return '';
    return raw
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .trim();
  }

  /// "2005 · Comedy, Drama · ★ 8.5" — the second line of a list tile.
  String get subtitle {
    final parts = <String>[];
    final year = premiered?.year;
    if (year != null) parts.add('$year');
    if (genres.isNotEmpty) parts.add(genres.take(2).join(', '));
    final r = rating;
    if (r != null) parts.add('★ ${r.toStringAsFixed(1)}');
    return parts.isEmpty ? 'TV show' : parts.join(' · ');
  }

  /// The show's page on TVmaze, built from the id (defence task 11).
  Uri get tvmazeUri =>
      Uri(scheme: 'https', host: 'www.tvmaze.com', path: '/shows/$id');

  @override
  bool operator ==(Object other) => other is Show && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
