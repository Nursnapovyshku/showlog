import '../../../core/api/api_exception.dart';
import '../models/catalogue_page.dart';
import '../models/network.dart';
import '../models/season.dart';
import '../models/show.dart';
import '../models/show_details.dart';
import 'catalogue_repository.dart';

/// Deterministic catalogue for USE_FAKES=true and for tests (R7, F11):
/// the same eight shows every time, no network, no images.
/// Set [failWith] to make every call throw that exception.
class FakeCatalogueRepository implements CatalogueRepository {
  FakeCatalogueRepository({this.latency = Duration.zero, this.pageSize = 6});

  final Duration latency;
  final int pageSize;

  /// When non-null, every call throws it (tests the error states).
  ApiException? failWith;

  /// How many times the API would have been asked (debounce tests).
  int searchCalls = 0;
  int browseCalls = 0;

  static const Network _nbc = Network(name: 'NBC', country: 'United States');
  static const Network _bbc = Network(
    name: 'BBC One',
    country: 'United Kingdom',
  );
  static const Network _hbo = Network(name: 'HBO', country: 'United States');

  static final List<Show> shows = List.unmodifiable([
    Show(
      id: 526,
      name: 'The Office',
      genres: const ['Comedy'],
      status: 'Ended',
      premiered: DateTime(2005, 3, 24),
      rating: 8.5,
      summary: '<p><b>The Office</b> is a mockumentary about office life.</p>',
      network: _nbc,
      officialSite: 'https://www.nbc.com/the-office',
      language: 'English',
    ),
    Show(
      id: 335,
      name: 'Sherlock',
      genres: const ['Drama', 'Crime', 'Mystery'],
      status: 'Ended',
      premiered: DateTime(2010, 7, 25),
      rating: 8.9,
      summary: '<p>A modern update of the Sherlock Holmes stories.</p>',
      network: _bbc,
      language: 'English',
    ),
    Show(
      id: 82,
      name: 'Game of Thrones',
      genres: const ['Drama', 'Adventure', 'Fantasy'],
      status: 'Ended',
      premiered: DateTime(2011, 4, 17),
      rating: 8.9,
      summary: '<p>Noble families fight for the Iron Throne.</p>',
      network: _hbo,
      language: 'English',
    ),
    Show(
      id: 431,
      name: 'Friends',
      genres: const ['Comedy', 'Romance'],
      status: 'Ended',
      premiered: DateTime(1994, 9, 22),
      rating: 8.5,
      summary: '<p>Six friends in New York City.</p>',
      network: _nbc,
      language: 'English',
    ),
    Show(
      id: 169,
      name: 'Breaking Bad',
      genres: const ['Drama', 'Crime', 'Thriller'],
      status: 'Ended',
      premiered: DateTime(2008, 1, 20),
      rating: 9.2,
      summary: '<p>A chemistry teacher turns to crime.</p>',
      language: 'English',
    ),
    Show(
      id: 1371,
      name: 'Westworld',
      genres: const ['Drama', 'Science-Fiction', 'Western'],
      status: 'Ended',
      premiered: DateTime(2016, 10, 2),
      rating: 8.1,
      network: _hbo,
      language: 'English',
    ),
    Show(
      id: 66,
      name: 'The Big Bang Theory',
      genres: const ['Comedy'],
      status: 'Ended',
      premiered: DateTime(2007, 9, 24),
      language: 'English',
    ),
    const Show(id: 999001, name: 'Untitled Pilot', status: 'In Development'),
  ]);

  static final Map<int, List<Season>> _seasons = {
    526: [
      Season(number: 1, episodeOrder: 6, premiereDate: DateTime(2005, 3, 24)),
      Season(number: 2, episodeOrder: 22, premiereDate: DateTime(2005, 9, 20)),
      Season(number: 3, episodeOrder: 25, premiereDate: DateTime(2006, 9, 21)),
    ],
    335: [
      Season(number: 1, episodeOrder: 3, premiereDate: DateTime(2010, 7, 25)),
      Season(number: 2, episodeOrder: 3, premiereDate: DateTime(2012, 1, 1)),
    ],
    82: [
      Season(number: 1, episodeOrder: 10, premiereDate: DateTime(2011, 4, 17)),
      Season(number: 2, episodeOrder: 10, premiereDate: DateTime(2012, 4, 1)),
    ],
    431: [
      Season(number: 1, episodeOrder: 24, premiereDate: DateTime(1994, 9, 22)),
      Season(number: 2, episodeOrder: 24, premiereDate: DateTime(1995, 9, 22)),
      Season(number: 3, episodeOrder: 25, premiereDate: DateTime(1996, 9, 22)),
      Season(number: 4, episodeOrder: 24, premiereDate: DateTime(1997, 9, 22)),
      Season(number: 5, episodeOrder: 24, premiereDate: DateTime(1998, 9, 22)),
      Season(number: 6, episodeOrder: 25, premiereDate: DateTime(1999, 9, 22)),
      Season(number: 7, episodeOrder: 24, premiereDate: DateTime(2000, 9, 22)),
      Season(number: 8, episodeOrder: 24, premiereDate: DateTime(2001, 9, 22)),
      Season(number: 9, episodeOrder: 24, premiereDate: DateTime(2002, 9, 22)),
      Season(number: 10, episodeOrder: 18, premiereDate: DateTime(2003, 9, 22)),
    ],
  };

  @override
  Future<CataloguePage> browse(int page) async {
    browseCalls++;
    await _delay();
    final start = page * pageSize;
    if (start >= shows.length) return const CataloguePage(shows: []);
    final end = (start + pageSize).clamp(0, shows.length);
    return CataloguePage(shows: shows.sublist(start, end), hasMore: true);
  }

  @override
  Future<CataloguePage> search(String query) async {
    searchCalls++;
    await _delay();
    final q = query.toLowerCase();
    return CataloguePage(
      shows: shows.where((s) => s.name.toLowerCase().contains(q)).toList(),
    );
  }

  @override
  Future<ShowDetails> getDetails(int id) async {
    await _delay();
    final show = shows.where((s) => s.id == id).firstOrNull;
    if (show == null) throw NotFoundException('show $id was not found');
    return ShowDetails(show: show, seasons: _seasons[id] ?? const []);
  }

  @override
  Future<List<Show>> getByIds(List<int> ids) async {
    await _delay();
    return shows.where((s) => ids.contains(s.id)).toList();
  }

  Future<void> _delay() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final error = failWith;
    if (error != null) throw error;
  }
}
