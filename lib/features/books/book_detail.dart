import '../../core/api/json_read.dart';
import 'book_link.dart';

/// Everything about one work: GET /works/{id}.json.
class BookDetail {
  const BookDetail({
    required this.id,
    required this.title,
    this.description,
    this.subjects = const [],
    this.links = const [],
    this.coverIds = const [],
    this.created,
  });

  final String id;
  final String title;
  final String? description;
  final List<String> subjects;
  final List<BookLink> links;
  final List<int> coverIds;
  final DateTime? created;

  factory BookDetail.fromJson(Map<String, dynamic> j) => BookDetail(
    id: j.str('key').replaceFirst('/works/', ''),
    title: j.str('title'),
    description: _text(j['description']),
    subjects: j.listOf<String>('subjects'),
    links: [
      for (final l in j.listOf<Map<String, dynamic>>('links'))
        BookLink.fromJson(l),
    ],
    coverIds: [for (final c in j.listOf<num>('covers')) c.toInt()],
    // nested: {"type": "/type/datetime", "value": "2009-12-09T06:52:50"}
    created: j.objOrNull('created')?.dateOrNull('value'),
  );

  Map<String, dynamic> toJson() => {
    'key': '/works/$id',
    'title': title,
    'description': description,
    'subjects': subjects,
    'links': [for (final l in links) l.toJson()],
    'covers': coverIds,
    if (created case final c?) 'created': {'value': c.toIso8601String()},
  };

  /// Open Library sends the description either as a plain string or as
  /// {"type": "/type/text", "value": "..."}; both are a String? here.
  static String? _text(Object? v) => switch (v) {
    null => null,
    String s => s,
    {'value': String s} => s,
    _ => throw FormatException('description: unexpected ${v.runtimeType}'),
  };

  /// Only the first few subjects are worth a chip.
  List<String> get topSubjects => subjects.take(8).toList();
}
