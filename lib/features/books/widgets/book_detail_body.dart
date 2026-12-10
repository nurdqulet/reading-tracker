import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/open_link.dart';
import '../book_detail.dart';
import '../book_detail_model.dart';

/// Description, subjects and links: the part that needs /works/{id}.json.
class BookDetailBody extends StatelessWidget {
  const BookDetailBody({super.key, required this.model});

  final BookDetailModel model;

  @override
  Widget build(BuildContext context) {
    if (model.error case final e?) {
      return ErrorView(error: e, onRetry: () => unawaited(model.load()));
    }
    final BookDetail? d = model.detail;
    if (d == null) return const LoadingView();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(d.description ?? 'No description on Open Library.'),
        const SizedBox(height: 16),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final s in d.topSubjects) Chip(label: Text(s))],
        ),
        const SizedBox(height: 8),
        for (final link in d.links)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.link),
            title: Text(link.title),
            onTap: () => unawaited(openLink(context, Uri.parse(link.url))),
          ),
      ],
    );
  }
}
