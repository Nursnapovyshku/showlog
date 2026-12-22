import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../watchlist/providers/watchlist_notifier.dart';

/// Navigation icon with the number of shows in the watchlist.
class WatchlistNavIcon extends StatelessWidget {
  const WatchlistNavIcon({super.key, this.selected = false});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    // select (R18): this badge rebuilds only when the count changes — not
    // when WatchlistNotifier flips isLoading, isSaving or the filter.
    final count = context.select<WatchlistNotifier, int>((n) => n.count);
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: Icon(selected ? Icons.live_tv : Icons.live_tv_outlined),
    );
  }
}
