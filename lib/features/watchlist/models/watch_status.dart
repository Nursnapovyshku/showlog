/// Where the user is with a show. Stored on the server as [json].
enum WatchStatus {
  planToWatch('plan_to_watch', 'Plan to watch'),
  watching('watching', 'Watching'),
  completed('completed', 'Completed'),
  dropped('dropped', 'Dropped');

  const WatchStatus(this.json, this.label);

  final String json;
  final String label;

  /// Unknown text → FormatException naming the field (R15).
  static WatchStatus fromJson(Object? value) {
    for (final status in values) {
      if (status.json == value) return status;
    }
    throw FormatException('status: unknown value "$value"');
  }

  /// For shared_preferences (the default filter): null = all.
  static WatchStatus? tryParse(String? value) {
    for (final status in values) {
      if (status.json == value) return status;
    }
    return null;
  }
}
