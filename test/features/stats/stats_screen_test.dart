import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/stats/stats_screen.dart';

import '../../fakes/fake_shelf_repository.dart';

Future<void> _pump(WidgetTester tester, ShelfModel m, {double width = 400}) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: m,
      child: MaterialApp(home: StatsScreen(onFindBooks: () {})),
    ),
  );
}

void main() {
  testWidgets('shows the numbers of the shelf', (tester) async {
    final m = ShelfModel(FakeShelfRepository()); // Dune reading, 1984 read
    await tester.runAsync(m.load);
    await _pump(tester, m);

    expect(find.text('1 of 2'), findsOneWidget); // books read
    expect(find.text('5.0'), findsOneWidget); // only 1984 is rated
    expect(find.text('568'), findsOneWidget); // 328 + 240 pages
  });

  testWidgets('two columns from 600 px, one below', (tester) async {
    final m = ShelfModel(FakeShelfRepository());
    await tester.runAsync(m.load);

    await _pump(tester, m, width: 400);
    final narrow = tester.getTopLeft(find.text('reading now')).dy;
    final firstNarrow = tester.getTopLeft(find.text('books read')).dy;
    expect(narrow, greaterThan(firstNarrow)); // below it

    await _pump(tester, m, width: 800);
    final wide = tester.getTopLeft(find.text('reading now')).dy;
    final firstWide = tester.getTopLeft(find.text('books read')).dy;
    expect(wide, firstWide); // beside it, same row
  });

  testWidgets('an empty shelf offers to find a book', (tester) async {
    final m = ShelfModel(FakeShelfRepository(seed: const []));
    await tester.runAsync(m.load);
    await _pump(tester, m);
    expect(find.text('Find a book'), findsOneWidget);
  });
}
