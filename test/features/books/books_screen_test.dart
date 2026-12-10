import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/books/books_model.dart';
import 'package:reading_tracker/features/books/books_screen.dart';

import '../../fakes/fake_book_repository.dart';

void main() {
  testWidgets('offline: the error view, and Retry loads the books', (
    tester,
  ) async {
    final repo = FakeBookRepository(fail: true);
    final model = BooksModel(repo);
    await tester.runAsync(model.load); // real timers outside the fake clock

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: BooksScreen()),
      ),
    );

    expect(find.textContaining('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.fail = false; // the network is back
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });
}
