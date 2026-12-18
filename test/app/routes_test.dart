import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/app.dart';
import 'package:reading_tracker/core/routes.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

const _entry = ShelfEntry(bookId: 'OL1W', title: 'Dune', author: 'F. H.');

void main() {
  // pushNamed<ShelfEntry>(Routes.entryForm) casts the route to
  // Route<ShelfEntry?>: a MaterialPageRoute<dynamic> fails the cast and
  // "Add to my shelf" and editing open nothing.
  test('the entry form route is typed: it returns the saved entry', () {
    final route = App.route(
      const RouteSettings(name: Routes.entryForm, arguments: _entry),
    );
    expect(route, isA<Route<ShelfEntry?>>());
  });

  test('other routes still open', () {
    expect(App.route(const RouteSettings(name: Routes.about)), isNotNull);
  });
}
