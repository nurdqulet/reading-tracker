# API responses, saved before any Dart was written

- `openlibrary_search_dune.json` — `GET https://openlibrary.org/search.json?q=dune&limit=2&fields=…`
  (note `number_of_pages_median` and the `docs` list nesting).
- `openlibrary_work_OL893414W.json` — `GET https://openlibrary.org/works/OL893414W.json`
  (nested `description`, `links[]`, `authors[].author.key`, `created.value`).
- `openlibrary_404.txt` — an unknown work id answers `404 Not Found`.
- `mockapi_shelf_list.json` — `GET https://6b1a74f59db001fe3a89831b.mockapi.io/api/v1/shelf`.
  Checked with curl: POST → 201, PUT → 200, DELETE → 200, GET /shelf/999 → 404.
  MockAPI adds its own `createdAt`, `name`, `avatar` fields; `ShelfEntry.fromJson` ignores them.
- MockAPI `shelf` — the Postman screenshots `postman_shelf_*.png` go here
  (GET list, POST → 201, PUT → 200, DELETE → 200, GET unknown id → 404).
