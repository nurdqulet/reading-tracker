/// Form rules as plain functions: unit-tested without a widget.
/// Each returns null when the value is fine, or the sentence to show.
abstract final class EntryValidators {
  static String? required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  static String? pages(String? v) {
    if (v == null || v.trim().isEmpty) return null; // optional
    final n = int.tryParse(v.trim());
    if (n == null) return 'Whole number, please';
    if (n < 0) return 'Cannot be negative';
    if (n > 20000) return 'That is not a book';
    return null;
  }

  /// Depends on another field: pages read cannot exceed the total.
  static String? pagesRead(String? read, String? total) {
    final basic = pages(read);
    if (basic != null) return basic;
    final r = int.tryParse(read?.trim() ?? '');
    final t = int.tryParse(total?.trim() ?? '');
    if (r != null && t != null && t > 0 && r > t) {
      return 'More than the $t pages of the book';
    }
    return null;
  }

  /// Depends on another field: finished on or after started.
  static String? finished(DateTime? started, DateTime? finished) {
    if (started == null || finished == null) return null;
    return finished.isBefore(started) ? 'Before the start date' : null;
  }
}
