import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import 'books_model.dart';
import 'widgets/books_body.dart';
import 'widgets/subject_chips.dart';

/// The catalogue tab: search box, subject chips, the list.
class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    unawaited(context.read<BooksModel>().search(''));
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<BooksModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Find books')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Title or author',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.clear),
                  onPressed: _clear,
                ),
              ),
              // As you type, with a pause (debounce, in the model);
              // Done on the keyboard searches at once.
              onChanged: context.read<BooksModel>().typed,
              onSubmitted: (q) =>
                  unawaited(context.read<BooksModel>().search(q)),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          SubjectChips(
            selected: m.subject,
            onSelected: (s) =>
                unawaited(context.read<BooksModel>().setSubject(s)),
          ),
          Expanded(
            child: BooksBody(
              model: m,
              onClear: _clear,
              onOpen: (book) => unawaited(
                Navigator.of(context).pushNamed(Routes.book, arguments: book),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
