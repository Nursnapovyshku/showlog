import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/widgets/adaptive_list.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/stale_banner.dart';
import '../providers/watchlist_notifier.dart';
import 'entry_tile.dart';
import 'status_filter_chips.dart';

/// Screen 4: the user's shows from MockAPI, with the four states (R21).
class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key, required this.onBrowse});

  /// "Browse shows" on the empty state — switches to the catalogue tab.
  final VoidCallback onBrowse;

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  @override
  void initState() {
    super.initState();
    final watchlist = context.read<WatchlistNotifier>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!watchlist.hasLoaded) unawaited(watchlist.load());
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WatchlistNotifier>();
    final error = state.error;
    final visible = state.visibleItems;
    final Widget content;
    if (state.isLoading && state.items.isEmpty) {
      content = const LoadingView();
    } else if (error != null && state.items.isEmpty) {
      content = ErrorView(error: error, onRetry: _reload);
    } else if (visible.isEmpty) {
      content = _empty(state);
    } else {
      content = AdaptiveList(
        itemCount: visible.length,
        itemBuilder: (context, i) => EntryTile(item: visible[i]),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      body: Column(
        children: [
          const StatusFilterChips(),
          // Rows are kept when a reload fails: say so honestly (F9).
          if (error != null && state.items.isNotEmpty)
            StaleBanner(text: ApiErrorText.of(error), onRetry: _reload),
          if (state.isLoading && state.items.isNotEmpty)
            const LinearProgressIndicator(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<WatchlistNotifier>().load(),
              child: content,
            ),
          ),
        ],
      ),
    );
  }

  void _reload() => unawaited(context.read<WatchlistNotifier>().load());

  /// The action depends on why the list is empty (defence task 6).
  Widget _empty(WatchlistNotifier state) {
    final filter = state.filter;
    if (filter != null && state.items.isNotEmpty) {
      return EmptyView(
        icon: Icons.filter_alt_off,
        message: 'No shows with the status "${filter.label}".',
        actionLabel: 'Show all',
        onAction: () => context.read<WatchlistNotifier>().setFilter(null),
      );
    }
    return EmptyView(
      icon: Icons.live_tv,
      message: 'Your watchlist is empty. Find a show and add it here.',
      actionLabel: 'Browse shows',
      onAction: widget.onBrowse,
    );
  }
}
