import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../shelf/shelf_model.dart';
import 'widgets/stats_grid.dart';

/// "Stats": what the shelf says about my reading. Four states, like
/// every list; the numbers come from ShelfModel.stats.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.onFindBooks});

  final VoidCallback onFindBooks;

  @override
  Widget build(BuildContext context) {
    final m = context.watch<ShelfModel>();
    final Widget body;
    if (m.loading && m.items.isEmpty) {
      body = const LoadingView();
    } else if (m.error case final e?) {
      body = ErrorView(error: e, onRetry: () => unawaited(m.load()));
    } else if (m.items.isEmpty) {
      body = EmptyView(
        message: 'No numbers yet: add a book to your shelf first.',
        actionLabel: 'Find a book',
        onAction: onFindBooks,
      );
    } else {
      body = StatsGrid(stats: m.stats);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: body,
    );
  }
}
