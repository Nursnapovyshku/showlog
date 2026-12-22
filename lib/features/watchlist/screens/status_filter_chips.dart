import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/watch_status.dart';
import '../providers/watchlist_notifier.dart';

/// All · Plan to watch · Watching · Completed · Dropped.
/// Drives the notifier's filter; the server data is not touched.
class StatusFilterChips extends StatelessWidget {
  const StatusFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    final filter = context.select<WatchlistNotifier, WatchStatus?>(
      (n) => n.filter,
    );
    void set(WatchStatus? value) =>
        context.read<WatchlistNotifier>().setFilter(value);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: filter == null,
            onSelected: (_) => set(null),
          ),
          for (final status in WatchStatus.values)
            ChoiceChip(
              label: Text(status.label),
              selected: filter == status,
              onSelected: (_) => set(status),
            ),
        ],
      ),
    );
  }
}
