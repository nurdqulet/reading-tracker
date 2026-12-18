# TEAM

Lab 2 is done **individually** (allowed by the instructor in the course chat,
02.12.2026). Every area has one owner; the same person reviews their own
pull requests, so each PR description says what was checked before merging.

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| `lib/core/api/` (ApiClient, ApiException, JSON reading) | Nurdaulet | Nurdaulet |
| `lib/core/storage/` (secure store, prefs keys) | Nurdaulet | Nurdaulet |
| `lib/core/widgets/` (four-state views) | Nurdaulet | Nurdaulet |
| `lib/features/books/` (catalogue: Open Library) | Nurdaulet | Nurdaulet |
| `lib/features/shelf/` (collection: CRUD on MockAPI) | Nurdaulet | Nurdaulet |
| `lib/features/auth/` (sign-in, token) | Nurdaulet | Nurdaulet |
| `lib/features/stats/` (Stats tab, the join with the catalogue) | Nurdaulet | Nurdaulet |
| `lib/features/settings/`, `lib/features/about/`, `lib/features/welcome/` | Nurdaulet | Nurdaulet |
| `test/` | Nurdaulet | Nurdaulet |
| Release (signing, env, icon, APK) | Nurdaulet | Nurdaulet |

## Backend

| Resource | Where | Base URL |
|---|---|---|
| Catalogue (read-only) | Open Library public API | `https://openlibrary.org` (`/search.json`, `/works/{id}.json`) |
| Covers | Open Library covers | `https://covers.openlibrary.org/b/id/{id}-M.jpg` |
| Collection (CRUD) | MockAPI.io, resource `shelf` | `https://6b1a74f59db001fe3a89831b.mockapi.io/api/v1/shelf` — `SHELF_HOST` in `env/*.json` |
| Sign-in | dummyjson.com | `https://dummyjson.com/auth/login` (real JWT) |

## Workflow

- Branches `feature/<name>`; one pull request per branch into `main`.
- Nothing reaches `main` without a PR; the PR description lists what was
  checked (`flutter analyze`, `flutter test`, run on the emulator).
- Merge commits (not squash), so the PR list is the history of the project.

## Contributions

```
git shortlog -sn   # pasted on the day of the defence
```

## Decisions

1. Reading tracker on Open Library: REST Countries started asking for an API key in 2026; Open Library needs none and has nested objects. — Nurdaulet
2. The collection lives on MockAPI.io: real HTTPS CRUD, the same URL from the emulator and a phone. — Nurdaulet
3. One `ApiClient` for three hosts; each repository builds its own `Uri.https(host, path)` and the host comes from `Env`. — Nurdaulet
4. JSON is read through `JsonRead` helpers, so a wrong type becomes `BadResponseException` naming the resource and the field. — Nurdaulet
5. The catalogue searches through the API's own `q=` and `subject=`, submitted on Done — no debounce timer to test. — Nurdaulet
6. The book list caches the last good answer in Documents with its timestamp; the banner says how old it is. — Nurdaulet
7. The shelf list always shows what the server answered: create, update and delete replace the local item with the server's copy. — Nurdaulet
8. Fakes are written first and are deterministic; `USE_FAKES=true` is the defence build. — Nurdaulet
