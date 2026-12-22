import '../models/catalogue_page.dart';
import '../models/show.dart';
import '../models/show_details.dart';

/// The catalogue as the rest of the app sees it (R7). Screens and
/// notifiers depend on this interface only — never on HTTP.
abstract interface class CatalogueRepository {
  /// One page of all shows through the API's own paging (F4).
  /// Page 0 falls back to the file cache when offline (R30).
  Future<CataloguePage> browse(int page);

  /// Search through the API's own query (R22, F4) — not a local filter.
  Future<CataloguePage> search(String query);

  /// One show with its seasons.
  Future<ShowDetails> getDetails(int id);

  /// Shows for the given ids, used for the watchlist join (F5).
  /// Ids the API no longer knows are simply absent from the result.
  Future<List<Show>> getByIds(List<int> ids);
}
