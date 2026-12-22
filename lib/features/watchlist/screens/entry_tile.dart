import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/routes.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../catalogue/screens/show_poster.dart';
import '../models/entry_form_args.dart';
import '../models/show_with_entry.dart';
import '../models/watch_entry.dart';
import '../providers/watchlist_notifier.dart';

enum _Action { edit, delete }

/// One watchlist row: poster and genres from TVmaze, progress from MockAPI.
class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.item});

  final ShowWithEntry item;

  @override
  Widget build(BuildContext context) {
    final entry = item.entry;
    final text = Theme.of(context).textTheme;
    final deleting =
        context.select<WatchlistNotifier, String?>((n) => n.deletingId) ==
        entry.id;
    final rating = entry.rating;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShowPoster(url: item.imageUrl),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: text.titleMedium),
                  Text(
                    [
                      entry.status.label,
                      if (item.genres.isNotEmpty) item.genres.first,
                      if (rating != null) '★ $rating/10',
                    ].join(' · '),
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: entry.progress),
                  const SizedBox(height: 4),
                  Text(entry.progressLabel, style: text.bodySmall),
                ],
              ),
            ),
            deleting
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : PopupMenuButton<_Action>(
                    tooltip: 'Actions',
                    onSelected: (a) => unawaited(_onAction(context, a)),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: _Action.edit, child: Text('Edit')),
                      PopupMenuItem(
                        value: _Action.delete,
                        child: Text('Delete'),
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Future<void> _onAction(BuildContext context, _Action action) async {
    switch (action) {
      case _Action.edit:
        final saved = await Navigator.pushNamed<Object?>(
          context,
          Routes.entryForm,
          arguments: EntryFormArgs.edit(entry: item.entry, show: item.show),
        );
        // R25: the form returns the saved entry; check null and mounted.
        if (saved is! WatchEntry || !context.mounted) return;
        _snack(context, 'Saved "${item.title}"');
      case _Action.delete:
        final sure = await ConfirmDialog.show(
          context,
          title: 'Remove "${item.title}"?',
          message: 'It will be removed from your watchlist on the server.',
          confirmLabel: 'Remove',
        );
        if (!sure || !context.mounted) return;
        try {
          await context.read<WatchlistNotifier>().delete(item.entry.id);
        } on ApiException catch (e) {
          if (context.mounted) _snack(context, ApiErrorText.of(e));
        }
    }
  }

  static void _snack(BuildContext context, String message) =>
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
}
