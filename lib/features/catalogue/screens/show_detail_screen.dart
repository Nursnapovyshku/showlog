import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/show.dart';
import '../providers/show_detail_notifier.dart';
import '../repositories/catalogue_repository.dart';
import 'seasons_section.dart';
import 'show_detail_info.dart';
import 'show_poster.dart';

/// Screen 3: one show. The basic data is already in [show] (from the list),
/// the seasons load here. From 600 px the poster stands beside the text
/// (LayoutBuilder, F6).
class ShowDetailScreen extends StatelessWidget {
  const ShowDetailScreen({super.key, required this.show, this.actions});

  final Show show;

  /// Extra buttons from other features (the watchlist's "Add" button),
  /// passed in by main.dart so catalogue does not import watchlist.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final notifier = ShowDetailNotifier(
          context.read<CatalogueRepository>(),
          show.id,
        );
        unawaited(notifier.load());
        return notifier;
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Show details')),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 600;
            final info = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShowDetailInfo(show: show),
                if (actions != null) ...[
                  const SizedBox(height: 8),
                  actions ?? const SizedBox.shrink(),
                ],
                const SizedBox(height: 16),
                const SeasonsSection(),
              ],
            );
            final poster = ShowPoster(url: show.imageUrl, width: 160);
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      poster,
                      const SizedBox(width: 24),
                      Expanded(child: info),
                    ],
                  )
                else ...[
                  Center(child: poster),
                  const SizedBox(height: 16),
                  info,
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
