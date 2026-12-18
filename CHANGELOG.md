# Changelog

## 1.1.1+4 — 2026-12-18

- Fix: "Add to my shelf" and tapping a shelf entry opened nothing. The form
  route was a `MaterialPageRoute<dynamic>`, and `pushNamed<ShelfEntry>`
  casts it to `Route<ShelfEntry?>`; the route is now typed. A test in
  `test/app/routes_test.dart` catches it.

## 1.1.0+3 — 2026-12-18

The final project: Lab 2 with more on top.

- Search as you type: the request goes out after a 400 ms pause, not on
  every key.
- The catalogue grows: the next page of Open Library's own paging loads
  when the end of the list is near; a "Load more" button for short lists,
  and a Retry under the list when a page fails.
- The join: books that are on my shelf show their status in the catalogue.
- A Stats tab: books read, reading now, want to read, pages, average
  rating, finished this year; two columns from 600 px.
- A welcome screen on the first launch.
- `docs/decisions.md`: fifteen decisions with the rejected alternative.
- Fix: Back on the sign-in screen no longer opens the catalogue without
  signing in (`initialRoute: '/login'` also pushed `/`; now
  `onGenerateInitialRoutes` starts with exactly one route).

## 1.0.1+2 — 2026-12-10

- The release is built from `env/prod.json` with the real MockAPI host;
  About shows `1.0.1 (2) · release · prod`.
- README: the fourteen-box release checklist with its proof.

## 1.0.0+1 — 2026-12-10

- First release: find books on Open Library (search, subjects, offline cache
  with "saved 2 h ago"), keep a shelf on MockAPI with create / edit /
  delete, sign in with a real JWT (dummyjson), settings with dark mode, a
  default subject and a profile photo, About screen.
