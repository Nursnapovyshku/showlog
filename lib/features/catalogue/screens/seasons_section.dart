import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_error_text.dart';
import '../providers/show_detail_notifier.dart';

/// The seasons part of the detail screen: loading · error + Retry · data.
class SeasonsSection extends StatelessWidget {
  const SeasonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShowDetailNotifier>();
    final text = Theme.of(context).textTheme;
    final error = state.error;
    final details = state.details;
    final Widget body;
    if (state.isLoading) {
      body = const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (error != null) {
      body = ListTile(
        leading: const Icon(Icons.error_outline),
        title: Text(ApiErrorText.of(error)),
        trailing: TextButton(
          onPressed: () => context.read<ShowDetailNotifier>().load(),
          child: const Text('Retry'),
        ),
      );
    } else if (details == null || details.seasons.isEmpty) {
      body = const ListTile(title: Text('No seasons announced yet.'));
    } else {
      final total = details.totalEpisodes;
      body = Column(
        children: [
          for (final season in details.seasons)
            ListTile(dense: true, title: Text(season.label)),
          if (total != null) ListTile(title: Text('$total episodes in total')),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Seasons', style: text.titleMedium),
        body,
      ],
    );
  }
}
