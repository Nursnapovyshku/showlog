import 'package:flutter/material.dart';

/// The poster of a show, or a TV icon when there is none, while it loads,
/// or when it fails to load (fake mode has no images at all).
class ShowPoster extends StatelessWidget {
  const ShowPoster({super.key, required this.url, this.width = 56});

  final String? url;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * 1.4;
    final placeholder = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(
        Icons.live_tv,
        size: width / 2,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
    final src = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: src == null
          ? placeholder
          : Image.network(
              src,
              width: width,
              height: height,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
              errorBuilder: (context, error, stack) => placeholder,
            ),
    );
  }
}
