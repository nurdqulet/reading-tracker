import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes.dart';
import '../../books/book.dart';
import '../shelf_entry.dart';
import '../shelf_model.dart';

/// "Add to my shelf" on a book's page: opens the form prefilled.
class AddToShelfButton extends StatelessWidget {
  const AddToShelfButton({super.key, required this.book});

  final Book book;

  Future<void> _add(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context).pushNamed<ShelfEntry>(
      Routes.entryForm,
      arguments: ShelfEntry(
        bookId: book.id,
        title: book.title,
        author: book.authorLine,
        coverId: book.coverId,
        totalPages: book.pages ?? 0,
      ),
    );
    if (saved == null) return; // the user went back
    messenger.showSnackBar(
      SnackBar(content: Text('"${saved.title}" is on your shelf')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // select: rebuild only when "is this book on the shelf" changes
    final onShelf = context.select((ShelfModel m) => m.contains(book.id));
    return FilledButton.icon(
      onPressed: onShelf ? null : () => unawaited(_add(context)),
      icon: Icon(onShelf ? Icons.check : Icons.bookmark_add),
      label: Text(onShelf ? 'On your shelf' : 'Add to my shelf'),
    );
  }
}
