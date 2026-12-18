import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/books_screen.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

import '../../fakes/fake_book_repository.dart';
import '../../fakes/fake_shelf_repository.dart';

/// A phone: below 600 px the catalogue is a list of ListTiles.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _app(BooksModel books, ShelfModel shelf) => MultiProvider(
  providers: [
    ChangeNotifierProvider.value(value: books),
    ChangeNotifierProvider.value(value: shelf),
  ],
  child: const MaterialApp(home: BooksScreen()),
);

void main() {
  testWidgets('offline: the error view, and Retry loads the books', (
    tester,
  ) async {
    final repo = FakeBookRepository(fail: true);
    final model = BooksModel(repo);
    await tester.runAsync(model.load); // real timers outside the fake clock

    await tester.pumpWidget(_app(model, ShelfModel(FakeShelfRepository())));

    expect(find.textContaining('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.fail = false; // the network is back
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('the join: a book on my shelf shows its status in the list', (
    tester,
  ) async {
    _phone(tester);
    final books = BooksModel(FakeBookRepository());
    final shelf = ShelfModel(FakeShelfRepository()); // Dune: Reading
    await tester.runAsync(() async {
      await books.load();
      await shelf.load();
    });

    await tester.pumpWidget(_app(books, shelf));

    final dune = find.ancestor(
      of: find.text('Dune'),
      matching: find.byType(ListTile),
    );
    expect(
      find.descendant(of: dune, matching: find.text('Reading')),
      findsOneWidget,
    );
    final lotr = find.ancestor(
      of: find.text('The Lord of the Rings'),
      matching: find.byType(ListTile),
    );
    expect(
      find.descendant(of: lotr, matching: find.byType(Chip)),
      findsNothing,
    );
  });

  testWidgets('a short list offers "Load more" and adds the next page', (
    tester,
  ) async {
    _phone(tester);
    final books = BooksModel(FakeBookRepository(pageSize: 3));
    await tester.runAsync(books.load);

    await tester.pumpWidget(_app(books, ShelfModel(FakeShelfRepository())));
    expect(find.byType(ListTile), findsNWidgets(3));

    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsNWidgets(5));
    expect(find.text('Load more'), findsNothing); // nothing left
  });
}
