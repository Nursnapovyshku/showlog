import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes.dart';
import '../../catalogue/models/show.dart';
import '../../catalogue/providers/show_detail_notifier.dart';
import '../models/entry_form_args.dart';
import '../models/watch_entry.dart';
import '../providers/watchlist_notifier.dart';

/// "Add to watchlist" on the show detail screen, or "In watchlist — edit"
/// when the show is already there (no duplicates).
class AddToWatchlistButton extends StatelessWidget {
  const AddToWatchlistButton({super.key, required this.show});

  final Show show;

  @override
  Widget build(BuildContext context) {
    final existing = context.select<WatchlistNotifier, WatchEntry?>(
      (n) => n.entryFor(show.id),
    );
    if (existing != null) {
      return OutlinedButton.icon(
        onPressed: () => unawaited(
          _open(context, EntryFormArgs.edit(entry: existing, show: show)),
        ),
        icon: const Icon(Icons.check),
        label: Text('In watchlist · ${existing.status.label}'),
      );
    }
    return FilledButton.icon(
      onPressed: () => unawaited(
        _open(
          context,
          EntryFormArgs.create(
            show: show,
            // read in the callback: the seasons may have loaded by now
            suggestedTotal: context
                .read<ShowDetailNotifier>()
                .details
                ?.totalEpisodes,
          ),
        ),
      ),
      icon: const Icon(Icons.playlist_add),
      label: const Text('Add to watchlist'),
    );
  }

  Future<void> _open(BuildContext context, EntryFormArgs args) async {
    final saved = await Navigator.pushNamed<Object?>(
      context,
      Routes.entryForm,
      arguments: args,
    );
    // R25: the form returns the saved entry; check null and mounted.
    if (saved is! WatchEntry || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('"${saved.showName}" saved')));
  }
}
