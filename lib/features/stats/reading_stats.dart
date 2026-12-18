import '../shelf/reading_status.dart';
import '../shelf/shelf_entry.dart';

/// Numbers about the shelf, computed once from the entries — never in
/// build(). A plain class: no Flutter, easy to test.
class ReadingStats {
  const ReadingStats({
    required this.total,
    required this.byStatus,
    required this.pagesRead,
    required this.averageRating,
    required this.finishedThisYear,
  });

  factory ReadingStats.of(List<ShelfEntry> entries, {required int year}) {
    final rated = [
      for (final e in entries)
        if (e.rating case final r?) r,
    ];
    return ReadingStats(
      total: entries.length,
      byStatus: {
        for (final s in ReadingStatus.values)
          s: entries.where((e) => e.status == s).length,
      },
      // A book marked Read counts in full, whatever pagesRead says.
      pagesRead: entries.fold(
        0,
        (sum, e) =>
            sum + (e.status == ReadingStatus.read ? e.totalPages : e.pagesRead),
      ),
      averageRating: rated.isEmpty
          ? null
          : rated.reduce((a, b) => a + b) / rated.length,
      finishedThisYear: entries
          .where(
            (e) => e.status == ReadingStatus.read && e.finishedAt?.year == year,
          )
          .length,
    );
  }

  final int total;
  final Map<ReadingStatus, int> byStatus;
  final int pagesRead;

  /// null when nothing is rated yet — not 0, which would be a real rating.
  final double? averageRating;
  final int finishedThisYear;

  /// 0.0 … 1.0: the share of the shelf that is read.
  double get readShare =>
      total == 0 ? 0 : (byStatus[ReadingStatus.read] ?? 0) / total;
}
