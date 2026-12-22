# The two APIs

Real responses fetched on 2026-12-23, shortened with `…`.
Postman screenshots of the same requests go next to this file as `postman_tvmaze.png` and `postman_mockapi.png`.

## 1. Catalogue: TVmaze (read-only, no key)

Base URL: `https://api.tvmaze.com`. Rate limit: 20 calls per 10 seconds per IP.

| Request | Used by | Answer |
|---|---|---|
| `GET /shows?page=0` | `browse(page)`, infinite scroll | 240 shows; `page=999` gives **404**, which the app reads as "no more pages" |
| `GET /search/shows?q=office` | `search(q)`, debounced | 10 results, `[{ "score": 0.69, "show": {…} }]` |
| `GET /shows/526?embed=seasons` | `getDetails(id)` | the show and its seasons |
| `GET /shows/{id}` | `getByIds(ids)` for the join | one show; `/shows/0` gives **404** |

`GET /shows/526?embed=seasons`:

```json
{
  "id": 526,
  "name": "The Office",
  "genres": ["Comedy"],
  "status": "Ended",
  "premiered": "2005-03-24",
  "officialSite": "http://www.nbc.com/the-office",
  "language": "English",
  "rating": { "average": 8.5 },
  "image": { "medium": "https://static.tvmaze.com/uploads/images/medium_portrait/481/1204342.jpg" },
  "network": { "name": "NBC", "country": { "name": "United States" } },
  "_embedded": {
    "seasons": [
      { "number": 1, "episodeOrder": 6, "premiereDate": "2005-03-24" },
      { "number": 2, "episodeOrder": 22, "premiereDate": "2005-09-20" },
      "…"
    ]
  }
}
```

The nested objects are `network.country.name`, `rating.average`, `image.medium` and `_embedded.seasons[]`.
`network`, `rating.average`, `image` and `episodeOrder` can be `null`, and the models handle that.

## 2. Watchlist: MockAPI.io (CRUD)

Base URL: `https://6b2ac5a1087af5a3abc9be40.mockapi.io`, resource `/watchlist`.

| Request | Used by | Status |
|---|---|---|
| `GET /watchlist` | `getAll()` | 200 |
| `POST /watchlist` | `create(entry)` | 201 |
| `PUT /watchlist/{id}` | `update(entry)` | 200 |
| `DELETE /watchlist/{id}` | `delete(id)` | 200 |
| `GET /watchlist/999` | (not found) | 404 `"Not found"` |

A record created from the app on the emulator:

```json
{
  "showId": 526,
  "showName": "The Office",
  "status": "plan_to_watch",
  "episodesWatched": 12,
  "totalEpisodes": 203,
  "rating": null,
  "startedOn": "2026-12-22T00:00:00.000",
  "note": null,
  "id": "1"
}
```

The schema in MockAPI is `id` (Object ID), `showId` (Number), `showName` (String), `status` (String), `episodesWatched` (Number), `totalEpisodes` (Number), `rating` (Number), `startedOn` (Date) and `note` (String).
