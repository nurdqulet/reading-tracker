# A planted crash, annotated

**What was planted.** In `Book.fromJson` the pages line was changed from
`j.intOrNull('number_of_pages_median')` to
`j['number_of_pages_median'] as int?`. Open Library sometimes sends a median
as `604.0`, and JSON does not promise an int. The test
`Book.fromJson reads a search result` feeds it `604.0`.

**The trace** (`flutter test test/features/books/book_test.dart`):

```
type 'double' is not a subtype of type 'int?' in type cast
package:reading_tracker/features/books/book.dart 29:40  new Book.fromJson
test\features\books\book_test.dart 16:20                main.<fn>
```

**Reading it, top to bottom:**

1. **Message** — `type 'double' is not a subtype of type 'int?' in type cast`:
   a `TypeError` from an `as`. A `double` arrived where the code promised `int?`.
2. **First own frame, with the column** — `book.dart 29:40  new Book.fromJson`:
   line 29, column 40 is exactly the `as int?` on the pages line. It is the
   first line from `package:reading_tracker`, so it is our bug, not Flutter's.
3. **The path** — `book_test.dart 16:20 main.<fn>`: the test called
   `Book.fromJson(valid)`. In the app, the path would be
   `HttpBookRepository.search` → `Book.fromJson`.

**The fix.** Read numbers as `num` and convert: `j.intOrNull(...)` does
`(v as num?)?.toInt()` through `JsonRead`, and a type that is really wrong
becomes `FormatException('number_of_pages_median: expected num?, got String')`,
which the repository turns into
`BadResponseException('books: number_of_pages_median: …')` — the resource and
the field, instead of a red screen.

**The test that guards it:** `book_test.dart` → *Book.fromJson reads a search
result; numbers come as num* (red with the planted line, green with the fix).
