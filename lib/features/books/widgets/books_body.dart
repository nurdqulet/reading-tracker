import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/stale_banner.dart';
import '../../shelf/shelf_model.dart';
import '../book.dart';
import '../books_model.dart';
import 'books_grid_or_list.dart';
import 'more_footer.dart';

/// The four states of the catalogue, one at a time.
class BooksBody extends StatelessWidget {
  const BooksBody({
    super.key,
    required this.model,
    required this.onOpen,
    required this.onClear,
  });

  final BooksModel model;
  final ValueChanged<Book> onOpen;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final m = model;
    final savedAt = m.savedAt;
    // The join: each catalogue book looked up on my shelf by its id.
    final shelf = context.select((ShelfModel s) => s.statusByBook);
    if (m.loading && m.items.isEmpty) return const LoadingView();
    if (m.error case final e?) {
      return ErrorView(error: e, onRetry: () => unawaited(m.load()));
    }
    if (m.items.isEmpty) {
      return EmptyView(
        message: 'No books found for this search.',
        actionLabel: 'Clear the search',
        onAction: onClear,
      );
    }
    return Column(
      children: [
        if (savedAt != null) StaleBanner(savedAt: savedAt),
        Expanded(
          child: RefreshIndicator(
            onRefresh: m.load,
            child: BooksGridOrList(
              books: m.items,
              onOpen: onOpen,
              onNearEnd: () => unawaited(m.loadMore()),
              shelf: shelf,
            ),
          ),
        ),
        MoreFooter(model: m),
      ],
    );
  }
}
