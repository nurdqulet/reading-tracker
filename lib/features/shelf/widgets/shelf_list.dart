import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/error_view.dart';
import '../shelf_entry.dart';
import '../shelf_model.dart';
import 'delete_dialog.dart';
import 'shelf_tile.dart';

/// The data state: swipe to delete (asks first), tap to edit.
class ShelfList extends StatelessWidget {
  const ShelfList({super.key, required this.model, required this.onEdit});

  final ShelfModel model;
  final ValueChanged<ShelfEntry> onEdit;

  /// The swipe is confirmed only after the server said yes: the list
  /// shows the server's answer, not a guess.
  Future<bool> _delete(BuildContext context, ShelfEntry e) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await confirmDelete(context, e.title)) return false;
    try {
      await model.delete(e.id ?? '');
      return true;
    } on ApiException catch (err) {
      messenger.showSnackBar(
        SnackBar(content: Text(ErrorView.describe(err).$2)),
      );
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = model.sorted;
    return RefreshIndicator(
      onRefresh: model.load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final e = items[i];
          return Dismissible(
            key: ValueKey(e.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Theme.of(context).colorScheme.errorContainer,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              child: const Icon(Icons.delete),
            ),
            confirmDismiss: (_) => _delete(context, e),
            child: ShelfTile(entry: e, onTap: () => onEdit(e)),
          );
        },
      ),
    );
  }
}
