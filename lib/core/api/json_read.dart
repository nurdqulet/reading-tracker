/// Typed reads from a JSON object that fail with the field's name.
///
/// `j['pages'] as int` fails with "int is not a subtype of String" and
/// no field; `j.integer('pages')` fails with "pages: expected num, got
/// String". Repositories turn that FormatException into
/// BadResponseException, adding the resource.
extension JsonRead on Map<String, dynamic> {
  T _req<T>(String key) {
    final v = this[key];
    if (v is T) return v;
    throw FormatException('$key: expected $T, got ${v.runtimeType}');
  }

  T? _opt<T>(String key) {
    final v = this[key];
    if (v == null) return null;
    if (v is T) return v;
    throw FormatException('$key: expected $T?, got ${v.runtimeType}');
  }

  String str(String key) => _req<String>(key);
  String? strOrNull(String key) => _opt<String>(key);

  /// Numbers are read as num: JSON does not promise 3 rather than 3.0.
  int integer(String key) => _req<num>(key).toInt();
  int? intOrNull(String key) => _opt<num>(key)?.toInt();
  double dbl(String key) => _req<num>(key).toDouble();

  DateTime date(String key) => _parseDate(key, str(key));
  DateTime? dateOrNull(String key) {
    final s = strOrNull(key);
    return s == null ? null : _parseDate(key, s);
  }

  Map<String, dynamic> obj(String key) => _req<Map<String, dynamic>>(key);
  Map<String, dynamic>? objOrNull(String key) =>
      _opt<Map<String, dynamic>>(key);

  /// A list of T; a missing list is empty.
  List<T> listOf<T>(String key) {
    final list = _opt<List<dynamic>>(key) ?? const [];
    return [
      for (final (i, v) in list.indexed)
        if (v is T)
          v
        else
          throw FormatException('$key[$i]: expected $T, got ${v.runtimeType}'),
    ];
  }

  DateTime _parseDate(String key, String s) {
    final d = DateTime.tryParse(s);
    if (d == null) throw FormatException('$key: not a date: "$s"');
    return d;
  }
}
