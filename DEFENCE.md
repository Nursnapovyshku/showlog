# Подготовка к защите ShowLog

Простым языком: как устроено приложение, где что лежит и как быстро сделать задания из пула.
Перед защитой запустите `flutter run --dart-define=USE_FAKES=true`: так приложение работает без интернета.

---

## 1. Что делает приложение

1. **Login.** Вводим `student@example.com` / `student123`. `AccountNotifier.signIn` проверяет данные через `FakeAuthRepository` и кладёт токен в Secure Storage. `AuthGate` видит, что пользователь вошёл, и показывает `HomeShell` с тремя вкладками.
2. **Shows (каталог).** Первая страница TVmaze (`/shows?page=0`, 240 сериалов).
   - Прокрутка вниз подгружает следующую страницу: это бесконечный скролл.
   - Если начать печатать, через 500 мс уходит **один** запрос `/search/shows?q=…`.
3. **Show details.** Открываем сериал через `Navigator.pushNamed(Routes.showDetail, arguments: show)`.
   - Видно вложенные объекты: сеть и страну (`network.country.name`) и сезоны (`_embedded.seasons`).
   - Есть кнопки «Open on TVmaze» и «Official site».
4. **Entry form.** Кнопка «Add to watchlist» открывает форму. Число серий подставляется само: это сумма серий по сезонам.
   - Валидация под полем: просмотрено не больше, чем всего; статус «Completed» значит, что просмотрены все серии.
   - Save отправляет POST на MockAPI, и форма возвращает сохранённую запись.
5. **Watchlist.** Записи с MockAPI, к которым присоединены сериалы TVmaze (`ShowWithEntry.join`). У каждой записи полоса прогресса.
   - Чипы фильтруют по статусу.
   - Меню ⋮ даёт Edit и Delete; Delete спрашивает подтверждение.
6. **Settings.** Фото с камеры, тёмная тема, фильтр по умолчанию и выход.
7. **About.** Версия, режим сборки (debug/release), режим данных (Fake/Real), окружение и хосты.

## 2. Архитектура: четыре слоя

```
Экран (виджеты)  →  ChangeNotifier (состояние)  →  Repository (интерфейс)  →  ApiClient (HTTP)
features/*/screens   features/*/providers          features/*/repositories     core/api
```

- **Экран** ничего не знает про HTTP. Он использует только `context.watch`, `read` и `select`.
- **ChangeNotifier** хранит `isLoading`, `error` и данные. Он не знает про `BuildContext`, `Navigator` и `SnackBar`.
- **Repository** — это `abstract interface class` и две реализации: `Http…` (настоящая) и `Fake…` (данные в памяти).
- **ApiClient** — единственный класс, который использует `package:http`. Это проверяет `tool/check_layers.sh`.
- **main.dart** — это «composition root»: только здесь решается, Fake или Http (`Env.useFakes`).

## 3. Путь данных от API до экрана (поиск)

1. `CatalogueScreen` → `TextField.onChanged` → `context.read<CatalogueNotifier>().onQueryChanged(text)`.
2. `CatalogueNotifier` ждёт 500 мс (`Timer`), затем вызывает `search()`: `isLoading = true`, потом `notifyListeners()`.
3. `HttpCatalogueRepository.search()` вызывает `ApiClient.get('/search/shows', query: {'q': …})`.
4. `ApiClient`: `Uri.https` → заголовки → `timeout(10 s)` → `_check` (статус) → `_decode` (JSON).
5. Репозиторий вызывает `Show.fromJson` для каждого результата, сохраняет кэш в файл и возвращает `CataloguePage`.
6. Notifier записывает `shows`, ставит `isLoading = false` и вызывает `notifyListeners()`.
7. `CatalogueBody` (через `context.watch`) перестраивается и показывает одно из четырёх состояний.

Если ответ на старый запрос пришёл позже нового, notifier его выбрасывает: каждый запрос получает номер (`_requestId`).

## 4. Ключевые понятия

| Понятие | Объяснение | Где |
|---|---|---|
| **Repository** | Прячет, откуда данные (сеть, кэш, память). Позволяет подменить реализацию на Fake. | `features/*/repositories/` |
| **ChangeNotifier** | Объект с состоянием. После изменения он вызывает `notifyListeners()`, и все, кто делает `watch`, перестраиваются. | `features/*/providers/` |
| **watch** | В `build`: подписаться и перестраиваться при каждом изменении. | `catalogue_body.dart` |
| **read** | В колбэках (`onPressed`): взять объект один раз, без подписки. В `build` так нельзя: экран не обновится. | `onRetry: () => context.read<…>().retry()` |
| **select** | Подписка только на одно поле. Бейдж на вкладке перестраивается, только когда меняется `count`. | `account/screens/watchlist_nav_icon.dart` |
| **Fake-режим** | `--dart-define=USE_FAKES=true`: `main.dart` создаёт `Fake…Repository`. Данные в памяти, всегда одинаковые, сеть не нужна. Через `failWith` можно сымитировать ошибку. | `main.dart`, `fake_*_repository.dart` |
| **Secure Storage** | Токен зашифрован в Keystore. `ApiClient` добавляет его как `Authorization: Bearer`. При выходе токен удаляется. | `core/storage/device_secure_store.dart` |
| **Файловый кэш** | Последний ответ каталога лежит в Documents (`{savedAt, data}`). Без сети показывается он и плашка «Offline — saved 5 min ago». | `core/storage/file_cache.dart`, `http_catalogue_repository.dart` |
| **SharedPreferences** | Тема, фильтр и путь к фото. Они читаются до `runApp`, поэтому тема не «мигает». | `settings_notifier.dart` |
| **LayoutBuilder** | При ширине ≥ 600 px каталог и watchlist показываются в две колонки, а экран сериала раскладывается в строку. | `core/widgets/adaptive_list.dart`, `show_detail_screen.dart` |

## 5. Ошибки API

`sealed class ApiException` (`core/api/api_exception.dart`) имеет 6 подклассов:

| Ситуация | Исключение | Что видит пользователь |
|---|---|---|
| Нет сети или таймаут | `NoConnectionException` | «You are offline» и Retry (или кэш с плашкой) |
| 401 | `UnauthorizedException` | `onUnauthorized`: выход и экран Login |
| 404 | `NotFoundException` | «gone» и кнопка Go back |
| Другие 4xx | `ClientException(code)` | Сообщение с кодом |
| 5xx | `ServerException(code)` | «The server is having trouble (503)» и Retry |
| Не JSON или неверный тип поля | `BadResponseException` | Общая ошибка, а в лог пишется `log()` с именем поля |

Тексты даёт `ApiErrorText.of` (exhaustive `switch` **без** `default`), иконки — `ErrorView`.
Если добавить новый подкласс, код не скомпилируется, пока его не добавят в оба `switch`.

## 6. CRUD

| Операция | Интерфейс | Notifier | Репозиторий | HTTP |
|---|---|---|---|---|
| Create | Сериал → Add to watchlist → Save | `save()` (id пустой) | `create` | `POST /watchlist` → 201 |
| Read | Вкладка Watchlist | `load()` | `getAll` | `GET /watchlist` |
| Update | ⋮ → Edit → Save | `save()` (id есть) | `update` | `PUT /watchlist/:id` |
| Delete | ⋮ → Delete → диалог | `delete(id)` | `delete` | `DELETE /watchlist/:id` |

Список меняется **только после ответа сервера**. При двойном нажатии Save срабатывает `if (isSaving) return null;`, и уходит один запрос.

## 7. Тесты

`flutter test`: 85 тестов, около 6–13 секунд, без сети.

- **Модели** (`test/features/*/models/`): валидный JSON, неверный тип, null-поля, вложенные объекты, join и валидаторы.
- **ApiClient** (`test/core/api/api_client_test.dart`): `MockClient` отвечает 401, 404, 500 или бросает SocketException.
- **Notifiers** (`test/features/*/providers/`): данные и NoConnection, debounce через `fakeAsync`, защита от двойного сохранения.
- **Виджеты:**
  - `catalogue_screen_test.dart`: 503 и Retry, две колонки;
  - `watchlist_screen_test.dart`: 503, пустой список, фильтр, удаление;
  - `entry_form_screen_test.dart`;
  - `auth_gate_test.dart`.

## 8. Сборка APK

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols/1.0.0 --dart-define-from-file=env/prod.json
```

- `--split-per-abi` делает отдельный APK на архитектуру. Для телефона нужен `arm64-v8a`.
- `--obfuscate --split-debug-info` шифрует имена классов. Символы для расшифровки стектрейсов лежат в `build/symbols/1.0.0`.
- Подпись берётся из `android/key.properties` и `android/app/upload-keystore.jks` (их нет в git!) через `build.gradle.kts`.
- Версия задаётся строкой `version: 1.0.0+1` в `pubspec.yaml`: `1.0.0` — это versionName, `1` — versionCode.
- Почему About показывает сборку 2001 или 4001: с `--split-per-abi` Flutter прибавляет к versionCode номер архитектуры.

---

## 9. Пул заданий: где и что менять

| Задание | Что делать | Файлы |
|---|---|---|
| **Новое nullable-поле** (например, `runtime`) | 1) `final int? runtime;`, конструктор, `copyWith`. 2) `fromJson`: `runtime: JsonRead.optInt(json, 'runtime')`. 3) `toJson`: `'runtime': runtime`. 4) Показать в `ShowDetailInfo` через `if (show.runtime != null)`. 5) Два теста: поле есть и поля нет. | `catalogue/models/show.dart`, `show_detail_info.dart`, `test/.../show_test.dart` |
| **Новое исключение** (например, 429) | 1) `final class TooManyRequestsException extends ApiException` в `api_exception.dart`. 2) В `ApiClient._check` до общего 4xx: `if (code == 429) throw …`. 3) `flutter analyze` покажет неполные `switch`: добавить ветки в `ApiErrorText.of` и `ErrorView`. 4) Тест с `MockClient`, который отвечает 429. | `core/api/*`, `core/widgets/error_view.dart` |
| **Фильтр** | Уже есть: `WatchlistNotifier.setFilter`, `visibleItems` и `StatusFilterChips`. Новый фильтр делается так же: поле, геттер с `where(...).toList()`, чип и тест. | `watchlist_notifier.dart`, `status_filter_chips.dart` |
| **Сортировка без изменения данных** | Геттер `[...visibleItems]..sort(...)`. Копия `[...]` не трогает исходный `items`. Тест проверяет порядок и что `items` не изменился. | `watchlist_notifier.dart` |
| **Валидатор, зависящий от другого поля** | Уже есть: `EntryValidators.episodesWatched(value, totalText, status)`. При изменении Total поле Watched проверяется заново: `_watchedKey.currentState?.validate()`. | `entry_validators.dart`, `entry_form_screen.dart` |
| **Производное значение (getter)** | Уже есть `episodesLeft` и `count`. Новый геттер показывается через `context.select<WatchlistNotifier, int>((n) => n.…)` и получает тест. | `watchlist_notifier.dart` |
| **Тест 503 и Retry** | Уже есть в `catalogue_screen_test.dart` и `watchlist_screen_test.dart` (`failWith: ServerException(503, …)`). | `test/features/*/screens/` |
| **Возраст кэша** | Уже сделано: `savedAt` пишется в файл, читается обратно, а `CataloguePage.ageLabel` форматирует его без пакетов. | `file_cache.dart`, `catalogue_page.dart` |
| **Пустое состояние с нужным действием** | Уже есть: если фильтр активен — «Show all», иначе — «Browse shows». В каталоге — «Clear search». | `watchlist_screen.dart`, `catalogue_body.dart` |
| **Запрос переживает уход с экрана** | Строка `if (!mounted) return;` (или `context.mounted`) после каждого `await`. В notifier есть флаг `_disposed`. | `entry_form_screen.dart`, `show_detail_notifier.dart` |
| **Duplicate / Share as text** | Share: `Clipboard.setData(ClipboardData(text: '${show.name} — ${show.subtitle}'))` и SnackBar. Duplicate: открыть форму с `entry.copyWith(id: '')`; тогда `isNew` равен true и уходит POST. | `show_detail_screen.dart`, `entry_tile.dart` |
| **Перенос значения в другое хранилище** | Секреты идут в `SecureStore`, маленькие настройки — в `SharedPreferences`, большие данные — в файл в Documents. Ключи лежат в `StorageKeys`. | `core/storage/` |
| **Смена версии** | `pubspec.yaml`: `version: 1.0.1+2`, запись в CHANGELOG, сборка командой из п. 8 с `symbols/1.0.1`, установка, проверка в About. | `pubspec.yaml`, `CHANGELOG.md` |
| **Изменить таймаут** | Параметр `timeout` у `ApiClient` (по умолчанию 10 с). Тест: сервер, который никогда не отвечает (`Completer`). | `api_client.dart`, `api_client_test.dart` |
| **Намеренный дефект** | 1) Воспроизвести симптом. 2) Найти слой. 3) Написать **красный** тест. 4) Исправить. 5) Тест зелёный. Типичные дефекты: `catch (e) {}`, `as double` на int, `read` в build, нет `mounted`, `Future` в build (About создаёт его один раз в State), временная папка для данных. Пример разбора — `docs/trace.md`. | `tool/check_layers.sh` ловит часть из них |

## 10. Сценарий демонстрации (2 минуты)

1. **0:00.** Открыть приложение, экран Login. Сказать: «токен хранится в Secure Storage». Ввести неверный пароль и показать ошибку. Ввести демо-данные и попасть в каталог.
2. **0:20.** Пролистать вниз: подгружается следующая страница. Набрать «office»: «один запрос через 500 мс, поиск на сервере».
3. **0:35.** Открыть The Office: сеть со страной, сезоны, кнопка Open on TVmaze.
4. **0:45.** Нажать Add to watchlist: поле Total уже заполнено. Ввести Watched больше Total, показать ошибку под полем, исправить, нажать Save.
5. **1:05.** Открыть Watchlist: новая запись, бейдж изменился (`select`). Нажать чип «Watching». В меню ⋮ нажать Delete, в диалоге — Cancel.
6. **1:25.** Settings: тёмная тема, камера (разрешение спрашивается при нажатии).
7. **1:40.** About: версия, release/debug, Fake/Real, хосты.
8. **1:50.** Сказать: «Всё это работает без сети через USE_FAKES=true. 85 тестов, analyze без замечаний».
