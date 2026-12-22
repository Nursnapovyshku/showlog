# ShowLog — proposal

## The user and the sentence

A student who watches several TV series at once **finds a show, adds it to a personal
watchlist and keeps track of how many episodes they have watched**, so they always know
where they stopped.

## Features (each a folder under `lib/features/`, one owner)

| Feature | What it does | Owner |
|---|---|---|
| `catalogue` | browse and search TV shows from TVmaze, show details with seasons | Nursnapovyshku |
| `watchlist` | the user's own list on MockAPI: add, edit progress, rate, delete | Nursnapovyshku |
| `account` | sign in / sign out, settings (dark mode, default filter, photo), About | Nursnapovyshku |

## Screens (seven)

| Screen | Shows | States |
|---|---|---|
| Login | e-mail + password, demo credentials | validation, button disabled in flight, server error |
| Shows (catalogue) | TVmaze shows, search-as-you-type, next page on scroll | loading · error + Retry · empty · data · offline banner |
| Show details | poster, genres, rating, network (nested), seasons, "Add to watchlist", open on TVmaze | loading · error · data |
| Watchlist | my shows with progress bars, status filter chips | loading · error + Retry · empty + action · data |
| Entry form | create / edit: status, episodes, rating, start date, note | validation beside fields, dirty-form guard |
| Settings | profile photo (camera), dark mode, default filter, sign out | permission flow |
| About | version (build), build mode, Fake/Real, environment, hosts, licences | — |

## Data

- **Catalogue — public, read-only:** TVmaze API `https://api.tvmaze.com`
  - `GET /shows?page=N` (the API's own paging, 404 after the last page)
  - `GET /search/shows?q=` (the API's own search)
  - `GET /shows/{id}?embed=seasons`
- **Collection — CRUD backend:** MockAPI.io resource `watchlist`
  (`https://6b1a4f9b9db001fe3a894836.mockapi.io/watchlist`).
- **Models:**
  - `Show(id, name, genres[], status, premiered?, rating?, imageUrl?, summary?, network?, officialSite?)`.
    Here `network` is a nested object `Network(name, country?)`, and `rating`, `image`, `premiered` and `network` are nullable.
  - `WatchEntry(id, showId, showName, status, episodesWatched, totalEpisodes, rating?, startedOn, note?)`. That is 9 fields, two of them nullable.
- **Join:** a watchlist row shows the TVmaze poster and genres of its show (`ShowWithEntry.join`).

## Storage and device

| What | Where |
|---|---|
| auth token, e-mail | `flutter_secure_storage` |
| dark mode, default filter, photo path | `shared_preferences` |
| last good catalogue list (+ time saved) | JSON file in the application documents directory |
| profile photo | camera via `image_picker` behind `permission_handler`, copied to documents |

## Split

An individual project: one person owns every area (see `TEAM.md`) and demos every feature.

## Risks

1. **TVmaze rate limit (20 calls / 10 s) or downtime.**
   - The catalogue falls back to the file cache with a stale banner.
   - The watchlist shows its rows without posters when the join request fails.
   - The demo can run with `USE_FAKES=true`.
2. **MockAPI free plan limits or an outage.** The app is demonstrated with `USE_FAKES=true`
   on the exam machine. The repository interface lets the backend be swapped for Mockoon
   without touching screens.
