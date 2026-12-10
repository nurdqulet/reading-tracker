import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../shelf/shelf_model.dart';

/// The count on the "My shelf" tab.
class ShelfBadgeIcon extends StatelessWidget {
  const ShelfBadgeIcon({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    // select, not watch: this rebuilds only when the COUNT changes —
    // not when loading flips or an entry's pages are edited.
    final count = context.select((ShelfModel m) => m.count);
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: Icon(selected ? Icons.bookmarks : Icons.bookmarks_outlined),
    );
  }
}
