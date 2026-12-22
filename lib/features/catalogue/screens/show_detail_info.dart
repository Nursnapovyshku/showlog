import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/show.dart';

/// Everything about one show, including the nested network object, and the
/// links opened with url_launcher (R27).
class ShowDetailInfo extends StatelessWidget {
  const ShowDetailInfo({super.key, required this.show});

  final Show show;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final premiered = show.premiered;
    final rating = show.rating;
    final site = show.officialSite;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(show.name, style: text.headlineSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [for (final g in show.genres) Chip(label: Text(g))],
        ),
        _Line('Status', show.status ?? 'Unknown'),
        if (premiered != null)
          _Line('Premiered', premiered.toIso8601String().substring(0, 10)),
        _Line('Network', show.network?.label ?? 'Streaming / unknown'),
        if (show.language != null) _Line('Language', show.language ?? ''),
        _Line('Rating', rating == null ? 'Not rated' : '★ $rating / 10'),
        const SizedBox(height: 8),
        if (show.plainSummary.isNotEmpty)
          Text(show.plainSummary, style: text.bodyMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => unawaited(_open(context, show.tvmazeUri)),
              icon: const Icon(Icons.open_in_browser),
              label: const Text('Open on TVmaze'),
            ),
            if (site != null)
              OutlinedButton.icon(
                onPressed: () => unawaited(_open(context, Uri.parse(site))),
                icon: const Icon(Icons.public),
                label: const Text('Official site'),
              ),
          ],
        ),
      ],
    );
  }

  /// launchUrl returns false when nothing can open the link — say so.
  static Future<void> _open(BuildContext context, Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not open $uri')));
    }
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
