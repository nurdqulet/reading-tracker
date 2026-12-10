import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/entry_validators.dart';

void main() {
  test('pages read cannot exceed the total pages', () {
    expect(EntryValidators.pagesRead('120', '300'), isNull);
    expect(EntryValidators.pagesRead('400', '300'), isNotNull);
    expect(EntryValidators.pagesRead('abc', '300'), 'Whole number, please');
  });

  test('finished cannot be before started', () {
    final start = DateTime(2026, 11, 20);
    expect(EntryValidators.finished(start, DateTime(2026, 11, 25)), isNull);
    expect(EntryValidators.finished(start, DateTime(2026, 11, 1)), isNotNull);
    expect(EntryValidators.finished(null, DateTime(2026, 11, 1)), isNull);
  });

  test('title is required', () {
    expect(EntryValidators.required('  '), 'Required');
    expect(EntryValidators.required('Dune'), isNull);
  });
}
