# Decisions

One line each: what was chosen, what was rejected, who owns it.

| # | Decision | Rejected alternative | Owner |
|---|---|---|---|
| 1 | Open Library is the catalogue | REST Countries: started to require an API key, and a key inside an APK is not a secret | Nurdaulet |
| 2 | The shelf (CRUD) lives on MockAPI.io | Mockoon on the laptop: the phone cannot reach `localhost`, and the demo would depend on the laptop | Nurdaulet |
| 3 | One `ApiClient` for three hosts, each repository gets its host from `Env` | A client per host: the same timeout and status mapping copied three times | Nurdaulet |
| 4 | Errors are a sealed `ApiException` with six cases, matched without `default` | One `Exception` with a message string: a new status would compile without a screen message | Nurdaulet |
| 5 | JSON is read through `JsonRead`, which names the bad field | `as int` casts everywhere: a wrong type says nothing about where | Nurdaulet |
| 6 | Search goes out as you type, after a 400 ms pause (`Timer` in `BooksModel`) | A request per keystroke ("dune" = four requests), or search only on Done | Nurdaulet |
| 7 | The catalogue grows by the API's own pages (`page`, `limit=20`, `numFound`) when less than a screen is left | Downloading 100 books at once, or filtering a list fetched whole | Nurdaulet |
| 8 | Only page one goes to the offline cache, with `savedAt` | Caching every page: a stale list of 200 books, and a file that grows forever | Nurdaulet |
| 9 | The shelf never guesses: create, edit and delete wait for the server and apply its copy | Optimistic update: a failed delete would leave a book that is gone on screen but not on the server | Nurdaulet |
| 10 | The join is `ShelfModel.statusByBook` (book id → status), looked up by the catalogue list | Asking the server for the shelf once per book in the list | Nurdaulet |
| 11 | Stats are a plain class `ReadingStats.of(entries)` read from `ShelfModel` | A second ChangeNotifier with its own copy of the shelf that could drift from the first | Nurdaulet |
| 12 | Token → secure storage; dark mode, subject, `onboarded` → shared_preferences; book cache and photo → files in Documents | Everything in shared_preferences: the token would be readable in plain text | Nurdaulet |
| 13 | The welcome screen is shown once, by a flag read in `main()` before `runApp` | Checking the flag inside the first screen: one frame of the wrong screen | Nurdaulet |
| 14 | Two layouts at 600 px through `LayoutBuilder` (catalogue grid, Stats in two columns) | `MediaQuery` screen width: wrong inside a split screen or a dialog | Nurdaulet |
| 15 | Fakes are written first and are deterministic; `USE_FAKES=true` is the build shown at the defence | Only real APIs: a demo that depends on the Wi-Fi in the exam room | Nurdaulet |
