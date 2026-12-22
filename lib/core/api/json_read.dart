/// Typed reads from decoded JSON. A wrong type throws a [FormatException]
/// whose message names the field, so the repository can turn it into a
/// BadResponseException "resource.field: ..." (R14, R15).
///
/// Numbers are read as `num` and converted (R14). No `!` anywhere.
class JsonRead {
  const JsonRead._();

  static String string(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value is String) return value;
    throw _wrong(field, 'String', value);
  }

  static String? optString(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value == null || value is String) return value as String?;
    throw _wrong(field, 'String?', value);
  }

  static int integer(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value is num) return value.toInt();
    throw _wrong(field, 'num', value);
  }

  static int? optInt(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value == null) return null;
    if (value is num) return value.toInt();
    throw _wrong(field, 'num?', value);
  }

  /// `8.5` and `8` both arrive here — never `as double` on an int (R14).
  static double? optDouble(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value == null) return null;
    if (value is num) return value.toDouble();
    throw _wrong(field, 'num?', value);
  }

  static DateTime date(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw _wrong(field, 'ISO-8601 date', value);
  }

  static DateTime? optDate(Map<String, dynamic> json, String field) {
    if (json[field] == null) return null;
    return date(json, field);
  }

  static List<String> stringList(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value == null) return const [];
    if (value is List && value.every((e) => e is String)) {
      return List.unmodifiable(value.cast<String>());
    }
    throw _wrong(field, 'List<String>', value);
  }

  static Map<String, dynamic>? optMap(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value == null) return null;
    if (value is Map<String, dynamic>) return value;
    throw _wrong(field, 'object', value);
  }

  static List<Map<String, dynamic>> mapList(
    Map<String, dynamic> json,
    String field,
  ) {
    final value = json[field];
    if (value == null) return const [];
    if (value is List && value.every((e) => e is Map<String, dynamic>)) {
      return value.cast<Map<String, dynamic>>();
    }
    throw _wrong(field, 'List<object>', value);
  }

  static FormatException _wrong(String field, String expected, Object? value) =>
      FormatException(
        '$field: expected $expected but was ${value.runtimeType}',
      );
}
