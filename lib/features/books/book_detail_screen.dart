import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/open_link.dart';
import '../shelf/widgets/add_to_shelf_button.dart';
import 'book.dart';
import 'book_detail_model.dart';
import 'book_repository.dart';
import 'widgets/book_detail_body.dart';
import 'widgets/book_header.dart';

/// Everything about one book. Its model lives exactly as long as the
/// screen: leave mid-load and the late answer is ignored.
class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final m = BookDetailModel(context.read<BookRepository>(), book.id);
        unawaited(m.load());
        return m;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(book.title, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(
              tooltip: 'Open in browser',
              icon: const Icon(Icons.open_in_browser),
              onPressed: () => unawaited(openLink(context, book.webUrl)),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            BookHeader(book: book),
            const SizedBox(height: 12),
            AddToShelfButton(book: book),
            const SizedBox(height: 16),
            Consumer<BookDetailModel>(
              builder: (_, m, _) => BookDetailBody(model: m),
            ),
          ],
        ),
      ),
    );
  }
}
