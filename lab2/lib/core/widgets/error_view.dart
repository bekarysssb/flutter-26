import 'package:flutter/material.dart';

import '../api/api_error_text.dart';
import '../api/api_exception.dart';

/// State 2 of 4 (R21): what went wrong, in one sentence, and Retry.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    // Exhaustive on purpose (R6): a new ApiException needs an icon here.
    final icon = switch (error) {
      NoConnectionException() => Icons.cloud_off_outlined,
      UnauthorizedException() => Icons.lock_outline,
      NotFoundException() => Icons.search_off,
      RequestException() => Icons.block,
      ServerException() => Icons.dns_outlined,
      BadResponseException() => Icons.error_outline,
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56),
            const SizedBox(height: 12),
            Text(apiErrorText(error), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
