import 'watch_status.dart';

/// Form rules for a watchlist entry, kept out of the widget so they are
/// unit-tested (R36). Each returns null when the value is valid.
class EntryValidators {
  const EntryValidators._();

  static String? totalEpisodes(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter the number of episodes';
    final number = int.tryParse(text);
    if (number == null) return 'Enter a whole number';
    if (number <= 0) return 'Must be greater than 0';
    return null;
  }

  /// Depends on two other fields: never more than the total, and
  /// "Completed" means every episode was watched.
  static String? episodesWatched(
    String? value,
    String? totalText,
    WatchStatus status,
  ) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter episodes watched (0 if not started)';
    final number = int.tryParse(text);
    if (number == null) return 'Enter a whole number';
    if (number < 0) return 'Cannot be negative';
    final total = int.tryParse(totalText?.trim() ?? '');
    if (total == null) return null; // the total field shows its own error
    if (number > total) return 'Cannot be more than $total';
    if (status == WatchStatus.completed && number != total) {
      return 'Completed means all $total episodes';
    }
    return null;
  }

  /// Optional: empty is fine, otherwise a whole number from 1 to 10.
  static String? rating(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final number = int.tryParse(text);
    if (number == null || number < 1 || number > 10) {
      return 'A whole number from 1 to 10, or empty';
    }
    return null;
  }
}
