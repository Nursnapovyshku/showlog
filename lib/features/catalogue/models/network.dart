import '../../../core/api/json_read.dart';

/// The TV channel of a show — a nested object inside [Show] with its own
/// fromJson (R13). TVmaze nests the country one level deeper:
/// `{"name": "NBC", "country": {"name": "United States", ...}}`.
class Network {
  const Network({required this.name, this.country});

  factory Network.fromJson(Map<String, dynamic> json) {
    final country = JsonRead.optMap(json, 'country');
    return Network(
      name: JsonRead.string(json, 'name'),
      country: country == null ? null : JsonRead.optString(country, 'name'),
    );
  }

  final String name;
  final String? country;

  Map<String, dynamic> toJson() => {
    'name': name,
    'country': country == null ? null : {'name': country},
  };

  /// "NBC (United States)" or just "NBC".
  String get label => country == null ? name : '$name ($country)';

  @override
  bool operator ==(Object other) =>
      other is Network && other.name == name && other.country == country;

  @override
  int get hashCode => Object.hash(name, country);
}
