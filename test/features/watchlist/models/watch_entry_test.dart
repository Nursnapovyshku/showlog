import 'package:flutter_test/flutter_test.dart';
import 'package:showlog/features/catalogue/models/show.dart';
import 'package:showlog/features/watchlist/models/show_with_entry.dart';
import 'package:showlog/features/watchlist/models/watch_entry.dart';
import 'package:showlog/features/watchlist/models/watch_status.dart';

/// The shape MockAPI returns for one `watchlist` record.
Map<String, dynamic> entryJson() => {
  'id': '7',
  'showId': 526,
  'showName': 'The Office',
  'status': 'watching',
  'episodesWatched': 12,
  'totalEpisodes': 24,
  'rating': 8,
  'startedOn': '2026-12-01T00:00:00.000',
  'note': 'Season 2',
};

void main() {
  test('fromJson reads every field', () {
    final e = WatchEntry.fromJson(entryJson());
    expect(e.id, '7');
    expect(e.showId, 526);
    expect(e.status, WatchStatus.watching);
    expect(e.episodesWatched, 12);
    expect(e.rating, 8);
    expect(e.startedOn, DateTime(2026, 12, 1));
    expect(e.note, 'Season 2');
  });

  test('nullable rating and note may be null', () {
    final e = WatchEntry.fromJson(
      entryJson()
        ..['rating'] = null
        ..['note'] = null,
    );
    expect(e.rating, isNull);
    expect(e.note, isNull);
  });

  test('a wrong type or an unknown status throws, naming the field', () {
    expect(
      () => WatchEntry.fromJson(entryJson()..['episodesWatched'] = '12'),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'm',
          contains('episodesWatched'),
        ),
      ),
    );
    expect(
      () => WatchEntry.fromJson(entryJson()..['status'] = 'paused'),
      throwsA(isA<FormatException>()),
    );
  });

  test('toJson → fromJson round-trips', () {
    final e = WatchEntry.fromJson(entryJson());
    expect(WatchEntry.fromJson(e.toJson()).toJson(), e.toJson());
  });

  test('progress, episodes left and the label are derived in the model', () {
    final e = WatchEntry.fromJson(entryJson());
    expect(e.progress, 0.5);
    expect(e.episodesLeft, 12);
    expect(e.progressLabel, '12 / 24 episodes (50%)');
    expect(e.copyWith(totalEpisodes: 0).progress, 0);
  });

  test('join puts the TVmaze show inside its entry, in server order', () {
    final office = WatchEntry.fromJson(entryJson());
    final gone = office.copyWith(id: '8').copyWithShow(1, 'Old Show');
    const show = Show(id: 526, name: 'The Office', genres: ['Comedy']);
    final rows = ShowWithEntry.join([office, gone], [show]);
    expect(rows.map((r) => r.title), ['The Office', 'Old Show']);
    expect(rows.first.genres, ['Comedy']);
    expect(rows.last.show, isNull, reason: 'falls back to the saved name');
  });
}

extension on WatchEntry {
  WatchEntry copyWithShow(int showId, String showName) => WatchEntry(
    id: id,
    showId: showId,
    showName: showName,
    status: status,
    episodesWatched: episodesWatched,
    totalEpisodes: totalEpisodes,
    startedOn: startedOn,
  );
}
