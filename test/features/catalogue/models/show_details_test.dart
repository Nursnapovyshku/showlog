import 'package:flutter_test/flutter_test.dart';
import 'package:showlog/features/catalogue/models/catalogue_page.dart';
import 'package:showlog/features/catalogue/models/show_details.dart';

import 'show_test.dart';

void main() {
  Map<String, dynamic> withSeasons(List<Map<String, dynamic>> seasons) =>
      officeJson()..['_embedded'] = {'seasons': seasons};

  test('seasons are parsed from _embedded and the episodes are summed', () {
    final details = ShowDetails.fromJson(
      withSeasons([
        {'number': 1, 'episodeOrder': 6, 'premiereDate': '2005-03-24'},
        {'number': 2, 'episodeOrder': 22, 'premiereDate': null},
        {'number': 3, 'episodeOrder': null},
      ]),
    );
    expect(details.seasons, hasLength(3));
    expect(details.seasons.first.label, 'Season 1 · 6 episodes · 2005');
    expect(details.totalEpisodes, 28);
  });

  test('no known episode count → totalEpisodes is null', () {
    expect(ShowDetails.fromJson(officeJson()).totalEpisodes, isNull);
    expect(
      ShowDetails.fromJson(
        withSeasons([
          {'number': 1, 'episodeOrder': null},
        ]),
      ).totalEpisodes,
      isNull,
    );
  });

  test('a season with a wrong type fails loudly', () {
    expect(
      () => ShowDetails.fromJson(
        withSeasons([
          {'number': 'one'},
        ]),
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('cache age label without a package', () {
    final now = DateTime(2026, 12, 22, 12);
    String age(Duration d) => CataloguePage.ageLabel(now.subtract(d), now);
    expect(age(const Duration(seconds: 20)), 'saved just now');
    expect(age(const Duration(minutes: 5)), 'saved 5 min ago');
    expect(age(const Duration(hours: 3)), 'saved 3 h ago');
    expect(age(const Duration(days: 1)), 'saved 1 day ago');
    expect(age(const Duration(days: 4)), 'saved 4 days ago');
  });
}
