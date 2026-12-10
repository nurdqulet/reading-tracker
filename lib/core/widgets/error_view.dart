import 'package:flutter/material.dart';

import '../api/api_exception.dart';

/// The error state of every screen: a sentence for each failure, and Retry.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  /// Exhaustive: no default. A new ApiException subclass does not compile
  /// until it has a sentence here.
  static (IconData, String) describe(ApiException e) => switch (e) {
    NoConnectionException() => (
      Icons.wifi_off,
      'No connection. Check the internet and try again.',
    ),
    UnauthorizedException() => (
      Icons.lock_outline,
      'Your session has expired. Sign in again.',
    ),
    NotFoundException() => (Icons.search_off, 'Not found on the server.'),
    ValidationException(:final message) => (Icons.rule, message),
    ServerException(:final status) => (
      Icons.cloud_off,
      'The server is having trouble ($status). Try again later.',
    ),
    BadResponseException() => (
      Icons.bug_report_outlined,
      'The server sent something we cannot read.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, text) = describe(error);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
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
