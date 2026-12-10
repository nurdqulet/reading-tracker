import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/shelf_screen.dart';

import '../../fakes/fake_shelf_repository.dart';

void main() {
  testWidgets('offline: the error view, and Retry shows the shelf', (
    tester,
  ) async {
    final repo = FakeShelfRepository(fail: true);
    final model = ShelfModel(repo);
    await tester.runAsync(model.load);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: MaterialApp(home: ShelfScreen(onFindBooks: () {})),
      ),
    );
    expect(find.textContaining('No connection'), findsOneWidget);

    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });
}
