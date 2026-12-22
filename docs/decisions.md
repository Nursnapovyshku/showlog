# Decisions (F14)

One line each: the decision, the alternative that was rejected, and the owner.
The owner of every decision is **Nursnapovyshku**, because this is an individual project (see TEAM.md).

| # | Decision | Rejected alternative | Owner |
|---|---|---|---|
| D1 | TVmaze for the catalogue: no API key, its own paging (`/shows?page=N`, 240 per page, 404 after the last) and search, and nested objects (`network.country`, `_embedded.seasons`). | TMDB: it needs an API key, and the key would have to ship inside the APK. | Nursnapovyshku |
| D2 | MockAPI.io for the watchlist (CRUD over https), named with its URL in TEAM.md. | json-server on the laptop: a real phone on mobile data cannot reach it. | Nursnapovyshku |
| D3 | The catalogue list grows in two ways, both against the API (F4): infinite scroll over TVmaze pages, and search-as-you-type with a 500 ms debounce in `CatalogueNotifier`. | Fetching one page and filtering it on the device, which the brief forbids. | Nursnapovyshku |
| D4 | The join (F5) lives in `ShowWithEntry.join(entries, shows)`. Shows come from a parallel `GET /shows/{id}` per entry, and a 404 simply leaves that show out. | Joining inside the screen: it cannot be unit-tested, and the screen would know two repositories. | Nursnapovyshku |
| D5 | `WatchEntry` stores `showName` next to `showId`, so a row still has a title when TVmaze is offline or has removed the show. | Hiding rows without a catalogue match, which looks like lost data. | Nursnapovyshku |
| D6 | The form pre-fills "Total episodes" from the sum of `episodeOrder` over the seasons on the detail screen. The user can still change it. | Asking the user to type 203 by hand for The Office. | Nursnapovyshku |
| D7 | The cross-field rules live in `EntryValidators`: watched ≤ total, and "Completed" means watched = total. They are tested in both input orders. | Checking them only on Save, so the error is not shown beside the field. | Nursnapovyshku |
| D8 | Login is local (`FakeAuthRepository`, demo account) in both modes. The token still goes through secure storage. | A public auth API: its token means nothing to MockAPI, so it adds a network dependency for no gain. | Nursnapovyshku |
| D9 | A 401 anywhere calls `onUnauthorized`, wired in `main.dart`: sign out, then `popUntil(first)`. The auth gate then shows Login. | Each screen handling 401 itself, where it is easy to forget one. | Nursnapovyshku |
| D10 | Model parsing goes through `JsonRead`, which throws `FormatException("field: expected …")`. Repositories turn that into `BadResponseException("show.field: …")` and `log()` it. | Raw `as` casts: a `TypeError` does not name the field. | Nursnapovyshku |
| D11 | The catalogue cache is one JSON file `{savedAt, data}` in the documents directory. It is used only on `NoConnectionException` and only for the same query; the banner reads "Offline — saved 5 min ago". | sqflite or Hive: a whole database dependency for one list. | Nursnapovyshku |
| D12 | `WatchlistNotifier.save` ignores a second call while `isSaving` is true, and a test proves `createCalls == 1`. Delete removes the row only after the server says yes. | Only disabling the button (a fast double tap can get through), and optimistic delete (a failed delete looks like success). | Nursnapovyshku |
| D13 | The two-column layout at ≥ 600 px is built by `AdaptiveList` with rows of `Expanded` cards, so the largest system font never overflows (F6). | `GridView.count(childAspectRatio: …)`, which clips text at 200 % font. | Nursnapovyshku |
| D14 | `permission_handler` is pinned to `^12.0.1`, because 13.x needs a newer Android Gradle Plugin than the Flutter 3.41 template. | Upgrading AGP and Kotlin by hand right before the release. | Nursnapovyshku |
| D15 | The sealed `ApiException` and its five subclasses share one file, because Dart requires subclasses of a sealed class to be in the same library. This is the only exception to "one class per file". | `part` files: more ceremony for no benefit. | Nursnapovyshku |
