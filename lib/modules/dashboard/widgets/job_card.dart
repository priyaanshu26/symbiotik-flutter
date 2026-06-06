import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/job_model.dart';
import '../controllers/dashboard_controller.dart';

/// A polished Material 3 card representing a single job listing.
///
/// All reactive state (bookmark toggling) is driven via the injected
/// [DashboardController] — zero local state.
class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.job,
    required this.controller,
  });

  final JobModel job;
  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Hero(
      tag: 'job_${job.slug}',
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          onTap: () => Get.toNamed(AppRoutes.jobDetail, arguments: job),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacing20,
                vertical: AppConstants.spacing20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header Row ──────────────────────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Company Avatar
                      _CompanyAvatar(
                        companyName: job.companyName,
                        colorScheme: colorScheme,
                      ),
                      const SizedBox(width: AppConstants.spacing12),

                      // Title + Company
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              job.title,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                                height: 1.35,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppConstants.spacing4),
                            Text(
                              job.companyName,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // Bookmark Button
                      Obx(() {
                        final isBookmarked =
                            controller.isBookmarked(job.slug);
                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(
                                scale: animation,
                                child: child,
                              ),
                          child: IconButton(
                            key: ValueKey(isBookmarked),
                            icon: Icon(
                              isBookmarked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isBookmarked
                                  ? colorScheme.error
                                  : colorScheme.onSurfaceVariant,
                            ),
                            onPressed: () =>
                                controller.toggleBookmark(job.slug),
                          ),
                        );
                      }),
                    ],
                  ),

                  const SizedBox(height: AppConstants.spacing12),
                  const Divider(height: 1),
                  const SizedBox(height: AppConstants.spacing12),

                  // ── Footer Row ──────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _MetaChip(
                          icon: Icons.location_on_outlined,
                          label: job.location,
                          colorScheme: colorScheme,
                        ),
                      ),
                      if (job.remote) ...[
                        const SizedBox(width: AppConstants.spacing8),
                        _RemoteBadge(colorScheme: colorScheme),
                      ],
                      if (job.jobTypes.isNotEmpty) ...[
                        const SizedBox(width: AppConstants.spacing8),
                        _JobTypeBadge(
                          type: job.jobTypes.first,
                          colorScheme: colorScheme,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Private Sub-widgets ───────────────────────────────────────────────────────

class _CompanyAvatar extends StatelessWidget {
  const _CompanyAvatar({
    required this.companyName,
    required this.colorScheme,
  });

  final String companyName;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final initials = companyName.isNotEmpty
        ? companyName.substring(0, companyName.length.clamp(0, 2)).toUpperCase()
        : '?';
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.colorScheme,
  });

  final IconData icon;
  final String label;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _RemoteBadge extends StatelessWidget {
  const _RemoteBadge({required this.colorScheme});
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      ),
      child: Text(
        'Remote',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: colorScheme.onTertiaryContainer,
        ),
      ),
    );
  }
}

class _JobTypeBadge extends StatelessWidget {
  const _JobTypeBadge({required this.type, required this.colorScheme});
  final String type;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      ),
      child: Text(
        type,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
