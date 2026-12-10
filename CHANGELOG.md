# Changelog

## Unreleased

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
