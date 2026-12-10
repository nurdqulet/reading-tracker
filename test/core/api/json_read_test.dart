import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/json_read.dart';

void main() {
  test('a number is read as num: 3.0 and 3 are both an int', () {
    final j = <String, dynamic>{'a': 3, 'b': 3.0};
    expect(j.integer('a'), 3);
    expect(j.integer('b'), 3);
  });

  test('a wrong type names the field', () {
    final j = <String, dynamic>{'pages': '300'};
    expect(
      () => j.integer('pages'),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('pages'),
        ),
      ),
    );
  });

  test('a missing optional field is null, a missing list is empty', () {
    final j = <String, dynamic>{};
    expect(j.strOrNull('review'), isNull);
    expect(j.listOf<String>('subjects'), isEmpty);
  });
}
