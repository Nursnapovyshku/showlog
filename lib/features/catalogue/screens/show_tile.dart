import 'package:flutter/material.dart';

import '../../../core/routes.dart';
import '../models/show.dart';
import 'show_poster.dart';

/// One row of the catalogue. Grows with the text (largest font, F6).
class ShowTile extends StatelessWidget {
  const ShowTile({super.key, required this.show});

  final Show show;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, Routes.showDetail, arguments: show),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShowPoster(url: show.imageUrl),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(show.name, style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(show.subtitle, style: text.bodyMedium),
                    if (show.network != null)
                      Text(show.network?.name ?? '', style: text.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
