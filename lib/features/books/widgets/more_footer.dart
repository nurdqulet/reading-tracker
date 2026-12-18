import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/widgets/error_view.dart';
import '../books_model.dart';

/// Under the list: the next page loading, its error with Retry,
/// or a "Load more" button when the list is too short to scroll.
class MoreFooter extends StatelessWidget {
  const MoreFooter({super.key, required this.model});

  final BooksModel model;

  @override
  Widget build(BuildContext context) {
    final m = model;
    if (m.loadingMore) return const LinearProgressIndicator();
    if (m.moreError case final e?) {
      return ListTile(
        dense: true,
        leading: Icon(ErrorView.describe(e).$1),
        title: Text(ErrorView.describe(e).$2),
        trailing: TextButton(
          onPressed: () => unawaited(m.loadMore()),
          child: const Text('Retry'),
        ),
      );
    }
    if (!m.hasMore) return const SizedBox.shrink();
    return TextButton(
      onPressed: () => unawaited(m.loadMore()),
      child: const Text('Load more'),
    );
  }
}
