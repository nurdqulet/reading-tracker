import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/error_view.dart';
import 'entry_validators.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_model.dart';
import 'widgets/date_field.dart';
import 'widgets/discard_dialog.dart';
import 'widgets/entry_text_fields.dart';
import '../../core/widgets/busy_button.dart';
import 'widgets/status_rating_row.dart';

/// Create and edit, one screen: [initial] without an id is a new entry.
/// Pops with the entry the server saved, or with nothing.
class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, required this.initial});

  final ShelfEntry initial;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _form = GlobalKey<FormState>();
  // Created once with the State, disposed with it.
  late final _title = TextEditingController(text: widget.initial.title);
  late final _author = TextEditingController(text: widget.initial.author);
  late final _total = TextEditingController(
    text: _num(widget.initial.totalPages),
  );
  late final _read = TextEditingController(
    text: _num(widget.initial.pagesRead),
  );
  late final _review = TextEditingController(text: widget.initial.review);
  late ReadingStatus _status = widget.initial.status;
  late int? _rating = widget.initial.rating;
  late DateTime? _started = widget.initial.startedAt;
  late DateTime? _finished = widget.initial.finishedAt;
  bool _dirty = false;
  bool _saving = false;

  static String _num(int n) => n == 0 ? '' : '$n';

  @override
  void dispose() {
    for (final c in [_title, _author, _total, _read, _review]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed([VoidCallback? apply]) => setState(() {
    apply?.call();
    _dirty = true;
  });

  ShelfEntry _entry() => widget.initial.copyWith(
    title: _title.text.trim(),
    author: _author.text.trim(),
    totalPages: int.tryParse(_total.text.trim()) ?? 0,
    pagesRead: int.tryParse(_read.text.trim()) ?? 0,
    status: _status,
    rating: () => _rating,
    review: () => _review.text.trim().isEmpty ? null : _review.text.trim(),
    startedAt: () => _started,
    finishedAt: () => _finished,
  );

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final shelf = context.read<ShelfModel>();
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final entry = _entry();
      final saved = entry.id == null
          ? await shelf.add(entry)
          : await shelf.update(entry);
      nav.pop(saved); // Save never asks: pop() is not blocked by PopScope
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(ErrorView.describe(e).$2)));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.initial.id == null;
    return PopScope<ShelfEntry>(
      canPop: !_dirty, // a clean form leaves without a question
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await askDiscard(context)) nav.pop();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(isNew ? 'Add to shelf' : 'Edit entry')),
        body: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              EntryTextFields(
                title: _title,
                author: _author,
                totalPages: _total,
                pagesRead: _read,
                onChanged: _changed,
              ),
              const SizedBox(height: 12),
              StatusRatingRow(
                status: _status,
                rating: _rating,
                onStatus: (s) => _changed(() => _status = s),
                onRating: (r) => _changed(() => _rating = r),
              ),
              DateField(
                label: 'Started',
                value: _started,
                onChanged: (d) => _changed(() => _started = d),
              ),
              DateField(
                label: 'Finished',
                value: _finished,
                validator: (d) => EntryValidators.finished(_started, d),
                onChanged: (d) => _changed(() => _finished = d),
              ),
              TextFormField(
                controller: _review,
                decoration: const InputDecoration(labelText: 'Review'),
                maxLines: 3,
                onChanged: (_) => _changed(),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
              ),
              const SizedBox(height: 24),
              BusyButton(saving: _saving, onSave: () => unawaited(_save())),
            ],
          ),
        ),
      ),
    );
  }
}
