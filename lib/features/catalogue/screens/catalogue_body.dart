import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/widgets/adaptive_list.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/stale_banner.dart';
import '../providers/catalogue_notifier.dart';
import 'show_tile.dart';

/// The four states of the catalogue list + the offline banner (R21, F9).
class CatalogueBody extends StatelessWidget {
  const CatalogueBody({
    super.key,
    required this.onClearSearch,
    required this.controller,
  });

  final VoidCallback onClearSearch;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogueNotifier>();
    final error = state.error;
    final Widget content;
    if (state.isLoading && state.shows.isEmpty) {
      content = const LoadingView();
    } else if (error != null) {
      content = ErrorView(
        error: error,
        onRetry: () => context.read<CatalogueNotifier>().retry(),
      );
    } else if (state.shows.isEmpty) {
      content = EmptyView(
        icon: Icons.search_off,
        message: 'No shows found for "${state.query}".',
        actionLabel: 'Clear search',
        onAction: onClearSearch,
      );
    } else {
      content = AdaptiveList(
        controller: controller,
        itemCount: state.shows.length,
        itemBuilder: (context, i) => ShowTile(show: state.shows[i]),
        footer: _footer(context, state),
      );
    }
    return Column(
      children: [
        if (state.isOffline)
          StaleBanner(
            text: state.offlineLabel(DateTime.now()),
            onRetry: () => context.read<CatalogueNotifier>().retry(),
          ),
        if (state.isLoading && state.shows.isNotEmpty)
          const LinearProgressIndicator(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<CatalogueNotifier>().retry(),
            child: content,
          ),
        ),
      ],
    );
  }

  /// "Loading the next page" or "could not load it — Retry".
  Widget? _footer(BuildContext context, CatalogueNotifier state) {
    final moreError = state.loadMoreError;
    if (moreError != null) {
      return ListTile(
        title: Text(ApiErrorText.of(moreError)),
        trailing: TextButton(
          onPressed: () => context.read<CatalogueNotifier>().loadMore(),
          child: const Text('Retry'),
        ),
      );
    }
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return null;
  }
}
