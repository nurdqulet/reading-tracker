import 'package:flutter/material.dart';

import '../../shelf/reading_status.dart';
import '../reading_stats.dart';
import 'stat_card.dart';

/// The cards: one column on a phone, two from 600 px (LayoutBuilder:
/// the space we are given, not the screen).
class StatsGrid extends StatelessWidget {
  const StatsGrid({super.key, required this.stats});

  final ReadingStats stats;

  @override
  Widget build(BuildContext context) {
    final s = stats;
    final avg = s.averageRating;
    final cards = [
      StatCard(
        icon: Icons.menu_book,
        value: '${s.byStatus[ReadingStatus.read]} of ${s.total}',
        label: 'books read',
        progress: s.readShare,
      ),
      StatCard(
        icon: Icons.auto_stories,
        value: '${s.byStatus[ReadingStatus.reading]}',
        label: 'reading now',
      ),
      StatCard(
        icon: Icons.bookmark_add_outlined,
        value: '${s.byStatus[ReadingStatus.wantToRead]}',
        label: 'want to read',
      ),
      StatCard(
        icon: Icons.description_outlined,
        value: '${s.pagesRead}',
        label: 'pages read',
      ),
      StatCard(
        icon: Icons.star_outline,
        value: avg == null ? '—' : avg.toStringAsFixed(1),
        label: 'average rating',
      ),
      StatCard(
        icon: Icons.event_available,
        value: '${s.finishedThisYear}',
        label: 'finished this year',
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 2 : 1;
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            for (var i = 0; i < cards.length; i += columns)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final c in cards.skip(i).take(columns))
                    Expanded(child: c),
                  // an odd last card keeps its width
                  if (cards.length - i < columns) const Spacer(),
                ],
              ),
          ],
        );
      },
    );
  }
}
