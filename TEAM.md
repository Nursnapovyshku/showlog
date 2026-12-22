# Team

Individual project: one developer owns every folder. There is no second reviewer, so each
pull request gets a self-review comment before it is merged (see Workflow).

| Name | GitHub | E-mail in commits |
|---|---|---|
| Nursnapovyshku | [@Nursnapovyshku](https://github.com/Nursnapovyshku) | nu_orynbassarov@kbtu.kz |

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| `lib/features/catalogue` + `test/features/catalogue` | Nursnapovyshku | self-review |
| `lib/features/watchlist` + `test/features/watchlist` | Nursnapovyshku | self-review |
| `lib/features/account` + `test/features/account` | Nursnapovyshku | self-review |
| `lib/core/api` | Nursnapovyshku | self-review |
| `lib/core/storage`, `lib/core/widgets` | Nursnapovyshku | self-review |
| `test/core`, `tool/check_layers.sh` | Nursnapovyshku | self-review |
| Release (signing, icon, splash, APKs, GitHub Releases) | Nursnapovyshku | self-review |

## Backend

| Resource | Service | Base URL |
|---|---|---|
| Catalogue (read-only) | TVmaze | `https://api.tvmaze.com` |
| Collection (CRUD) | MockAPI.io | `https://6b2ac5a1087af5a3abc9be40.mockapi.io/watchlist` |

## Workflow

- One branch per change: `feature/<name>` or `release/<version>`.
- Every change reaches `main` through a pull request.
- Before merging, the PR gets a self-review comment with the checklist:
  `flutter analyze`, `dart format`, `flutter test`, `tool/check_layers.sh`.
- The owner merges with a merge commit, so the PR list is the history of the project.
- Commit messages name the change (`add offline cache for the catalogue`), never `fix` / `wip` / `final`.

## Contributions

Filled in with `git shortlog -sn HEAD` on the day of the defence.

## Decisions

The full list with the rejected alternatives is in [docs/decisions.md](docs/decisions.md).

1. TVmaze as the catalogue: no API key, has its own paging and search, nested objects. — Nursnapovyshku
2. MockAPI.io as the CRUD backend: https from a real phone with no setup. — Nursnapovyshku
3. Provider + ChangeNotifier for state: the course stack, nothing generated. — Nursnapovyshku
4. Fake repositories first: the app runs with `USE_FAKES=true` and no network. — Nursnapovyshku
5. The watchlist stores `showName` next to `showId`, so a row still has a title when TVmaze is unreachable. — Nursnapovyshku
