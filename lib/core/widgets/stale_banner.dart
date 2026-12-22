import 'package:flutter/material.dart';

/// Shown above a list that is showing cached / last-known data.
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.tertiaryContainer,
      child: ListTile(
        leading: Icon(Icons.cloud_off, color: scheme.onTertiaryContainer),
        title: Text(text, style: TextStyle(color: scheme.onTertiaryContainer)),
        trailing: TextButton(onPressed: onRetry, child: const Text('Retry')),
      ),
    );
  }
}
