import 'package:flutter/material.dart';

import '../api/api_error_text.dart';
import '../api/api_exception.dart';

/// State 2 of 4: error. The icon and the action depend on the exception
/// type (exhaustive switch): 404 offers "Go back", everything else Retry.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final icon = switch (error) {
      NoConnectionException() => Icons.wifi_off,
      UnauthorizedException() => Icons.lock_outline,
      NotFoundException() => Icons.search_off,
      ClientException() => Icons.block,
      ServerException() => Icons.cloud_off,
      BadResponseException() => Icons.error_outline,
    };
    final canGoBack = error is NotFoundException && Navigator.canPop(context);
    return ListView(
      // A ListView so RefreshIndicator still works on the error state.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        Icon(icon, size: 56, color: Theme.of(context).colorScheme.error),
        const SizedBox(height: 16),
        Text(
          ApiErrorText.of(error),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        Center(
          child: canGoBack
              ? FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Go back'),
                )
              : FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
        ),
      ],
    );
  }
}
