import 'package:flutter_test/flutter_test.dart';
import 'package:showlog/features/watchlist/models/entry_validators.dart';
import 'package:showlog/features/watchlist/models/watch_status.dart';

void main() {
  const watching = WatchStatus.watching;

  test('total episodes: required, whole, positive', () {
    expect(EntryValidators.totalEpisodes(''), isNotNull);
    expect(EntryValidators.totalEpisodes('ten'), 'Enter a whole number');
    expect(EntryValidators.totalEpisodes('0'), 'Must be greater than 0');
    expect(EntryValidators.totalEpisodes('24'), isNull);
  });

  test('episodes watched cannot exceed the total — in both input orders', () {
    // total typed first, then too many watched
    expect(EntryValidators.episodesWatched('30', '24', watching), isNotNull);
    // watched typed first (total still empty) → no cross error yet …
    expect(EntryValidators.episodesWatched('30', '', watching), isNull);
    // … then the total is typed and the field is re-validated
    expect(
      EntryValidators.episodesWatched('30', '24', watching),
      'Cannot be more than 24',
    );
    expect(EntryValidators.episodesWatched('24', '24', watching), isNull);
    expect(EntryValidators.episodesWatched('-1', '24', watching), isNotNull);
  });

  test('"Completed" means every episode was watched', () {
    expect(
      EntryValidators.episodesWatched('10', '24', WatchStatus.completed),
      'Completed means all 24 episodes',
    );
    expect(
      EntryValidators.episodesWatched('24', '24', WatchStatus.completed),
      isNull,
    );
  });

  test('rating is optional, otherwise 1–10', () {
    expect(EntryValidators.rating(''), isNull);
    expect(EntryValidators.rating('7'), isNull);
    expect(EntryValidators.rating('0'), isNotNull);
    expect(EntryValidators.rating('11'), isNotNull);
    expect(EntryValidators.rating('7.5'), isNotNull);
  });
}
