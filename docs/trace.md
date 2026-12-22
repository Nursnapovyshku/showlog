# A real stack trace, annotated (R38)

**Planted on 2026-12-23.** In `lib/features/watchlist/models/show_with_entry.dart` the map lookup was replaced by a search with no fallback:

```dart
// before (correct)
entries.map((e) => ShowWithEntry(entry: e, show: byId[e.showId])),
// planted defect
entries.map((e) => ShowWithEntry(entry: e, show: shows.firstWhere((s) => s.id == e.showId))),
```

**Output** of `flutter test test/features/watchlist/models`, copied as it was printed:

```
00:00 +9 -1: B:/test/features/watchlist/models/watch_entry_test.dart: join puts the TVmaze show inside its entry, in server order [E]
  Bad state: No element
  dart:collection                                                       ListBase.firstWhere
  package:showlog/features/watchlist/models/show_with_entry.dart 22:62  ShowWithEntry.join.<fn>
  dart:core                                                             new List.unmodifiable
  package:showlog/features/watchlist/models/show_with_entry.dart 21:17  ShowWithEntry.join
  b:/test/features/watchlist/models/watch_entry_test.dart 76:32         main.<fn>

00:00 +9 -1: Some tests failed.
```

| Part | Reading |
|---|---|
| **Message** | `Bad state: No element`: `firstWhere` found no match and had no `orElse`. |
| **First frame** | `dart:collection ListBase.firstWhere`. This is SDK code, not ours, so skip it. |
| **First own frame** | `show_with_entry.dart 22:62`: line 22, column 62 is the `shows.firstWhere(...)` call inside the closure passed to `map`. |
| **Path to the cause** | Frame `21:17` is `List.unmodifiable(...)`, which runs the lazy `map` and therefore the closure. The test (`watch_entry_test.dart 76:32`) joins an entry whose show is *not* in the TVmaze list. That is a real case: TVmaze is offline, or the show was deleted. So "every entry has a show" was a wrong assumption. |
| **Fix** | Go back to the map lookup `byId[e.showId]`, which gives `null`. The row then falls back to `entry.showName` (decision D5). |
| **Lesson** | Read the first frame you own, then ask which value was wrong there and who should have set it. The test that caught it, "join … in server order", includes a missing show on purpose. |

The defect was reverted right after this output was taken, and `git diff` was empty again.
