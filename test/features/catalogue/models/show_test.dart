import 'package:flutter_test/flutter_test.dart';
import 'package:showlog/features/catalogue/models/show.dart';

/// Trimmed real answer of GET https://api.tvmaze.com/shows/526
Map<String, dynamic> officeJson() => {
  'id': 526,
  'name': 'The Office',
  'genres': ['Comedy'],
  'status': 'Ended',
  'premiered': '2005-03-24',
  'rating': {'average': 8.5},
  'image': {'medium': 'https://static.tvmaze.com/m.jpg'},
  'summary': '<p><b>The Office</b> is a mockumentary &amp; more.</p>',
  'network': {
    'id': 1,
    'name': 'NBC',
    'country': {'name': 'United States', 'code': 'US'},
  },
  'officialSite': 'http://www.nbc.com/the-office',
  'language': 'English',
};

void main() {
  test('fromJson reads the show and its nested network', () {
    final show = Show.fromJson(officeJson());
    expect(show.id, 526);
    expect(show.name, 'The Office');
    expect(show.genres, ['Comedy']);
    expect(show.premiered, DateTime(2005, 3, 24));
    expect(show.rating, 8.5);
    expect(show.imageUrl, 'https://static.tvmaze.com/m.jpg');
    expect(show.network?.name, 'NBC');
    expect(show.network?.country, 'United States');
  });

  test('an int rating is read as num, not cast to double', () {
    final json = officeJson()..['rating'] = {'average': 8};
    expect(Show.fromJson(json).rating, 8.0);
  });

  test('nullable parts may be null', () {
    final json = officeJson()
      ..['image'] = null
      ..['rating'] = {'average': null}
      ..['network'] = null
      ..['premiered'] = null;
    final show = Show.fromJson(json);
    expect(show.imageUrl, isNull);
    expect(show.rating, isNull);
    expect(show.network, isNull);
    expect(show.premiered, isNull);
    expect(show.subtitle, 'Comedy');
  });

  test('a wrong type throws FormatException naming the field', () {
    final json = officeJson()..['rating'] = {'average': '8.5'};
    expect(
      () => Show.fromJson(json),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'msg',
          contains('average'),
        ),
      ),
    );
    expect(
      () => Show.fromJson(officeJson()..['id'] = '526'),
      throwsA(isA<FormatException>()),
    );
  });

  test('toJson → fromJson round-trips (the file cache relies on it)', () {
    final show = Show.fromJson(officeJson());
    final again = Show.fromJson(show.toJson());
    expect(again.name, show.name);
    expect(again.rating, show.rating);
    expect(again.premiered, show.premiered);
    expect(again.network, show.network);
    expect(again.imageUrl, show.imageUrl);
    expect(again.toJson(), show.toJson());
  });

  test('plainSummary strips tags and entities; uri is built from the id', () {
    final show = Show.fromJson(officeJson());
    expect(show.plainSummary, 'The Office is a mockumentary & more.');
    expect(show.tvmazeUri.toString(), 'https://www.tvmaze.com/shows/526');
    expect(show.subtitle, '2005 · Comedy · ★ 8.5');
  });
}
