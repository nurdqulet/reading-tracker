import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'shelf_entry.dart';
import 'shelf_model.dart';
import 'widgets/shelf_list.dart';

/// "My shelf": the same four states as the catalogue, same view widgets.
class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key, required this.onFindBooks});

  /// Switches to the catalogue tab (the empty state's action).
  final VoidCallback onFindBooks;

  Future<void> _edit(BuildContext context, ShelfEntry e) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context)
        .pushNamed<ShelfEntry>(Routes.entryForm, arguments: e);
    if (saved == null) return; // Back or Discard
    messenger.showSnackBar(SnackBar(content: Text('Saved "${saved.title}"')));
  }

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
        message: 'Your shelf is empty. Find a book and add it here.',
        actionLabel: 'Find a book',
        onAction: onFindBooks,
      );
    } else {
      body = ShelfList(model: m, onEdit: (e) => unawaited(_edit(context, e)));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('My shelf')),
      body: body,
    );
  }
}
