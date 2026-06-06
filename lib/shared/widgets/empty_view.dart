import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

/// Displayed when the search query produces no results.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.message = 'Try another keyword.'});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🔍',
              style: TextStyle(fontSize: 64),
            ),
            const SizedBox(height: AppConstants.spacing24),
            Text(
              'No jobs found',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppConstants.spacing8),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
