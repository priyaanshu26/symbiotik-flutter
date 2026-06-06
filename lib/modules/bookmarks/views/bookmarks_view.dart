import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../modules/dashboard/controllers/dashboard_controller.dart';
import '../../../data/models/job_model.dart';
import '../controllers/bookmarks_controller.dart';

/// Screen that shows all bookmarked jobs.
///
/// Reads reactively from [DashboardController.bookmarks] so any
/// bookmark toggle on the dashboard is immediately reflected here.
class BookmarksView extends GetView<BookmarksController> {
  const BookmarksView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // DashboardController is always available — it owns the bookmarks state.
    final dash = Get.find<DashboardController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Saved Jobs',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: Get.back,
          tooltip: 'Back',
        ),
      ),
      body: Obx(() {
        // Derive bookmarked jobs reactively from DashboardController
        final bookmarkedJobs = dash.jobs
            .where((job) => dash.bookmarks.contains(job.slug))
            .toList();

        if (bookmarkedJobs.isEmpty) {
          return _EmptyBookmarks(colorScheme: colorScheme, textTheme: textTheme);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Count header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacing16,
                AppConstants.spacing16,
                AppConstants.spacing16,
                AppConstants.spacing4,
              ),
              child: Text(
                '${bookmarkedJobs.length} saved ${bookmarkedJobs.length == 1 ? 'job' : 'jobs'}',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // Job list
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacing16,
                  vertical: AppConstants.spacing8,
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: bookmarkedJobs.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppConstants.spacing12),
                itemBuilder: (context, index) {
                  final job = bookmarkedJobs[index];
                  return _BookmarkCard(
                    job: job,
                    colorScheme: colorScheme,
                    textTheme: textTheme,
                    onRemove: () => dash.toggleBookmark(job.slug),
                    onTap: () =>
                        Get.toNamed(AppRoutes.jobDetail, arguments: job),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}

// ── Private Widgets ───────────────────────────────────────────────────────────

class _EmptyBookmarks extends StatelessWidget {
  const _EmptyBookmarks({
    required this.colorScheme,
    required this.textTheme,
  });

  final ColorScheme colorScheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: colorScheme.errorContainer.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_border_rounded,
                size: 48,
                color: colorScheme.error,
              ),
            ),
            const SizedBox(height: AppConstants.spacing24),
            Text(
              'No saved jobs yet',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppConstants.spacing8),
            Text(
              'Tap the ♡ on any job card to save it here.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppConstants.spacing32),
            FilledButton.icon(
              onPressed: Get.back,
              icon: const Icon(Icons.search_rounded),
              label: const Text('Browse Jobs'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacing24,
                  vertical: AppConstants.spacing12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusLarge),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard({
    required this.job,
    required this.colorScheme,
    required this.textTheme,
    required this.onRemove,
    required this.onTap,
  });

  final JobModel job;
  final ColorScheme colorScheme;
  final TextTheme textTheme;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppConstants.spacing16),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Company avatar
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusMedium),
                ),
                alignment: Alignment.center,
                child: Text(
                  job.companyName.isNotEmpty
                      ? job.companyName
                          .substring(
                            0,
                            job.companyName.length.clamp(0, 2),
                          )
                          .toUpperCase()
                      : '?',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: AppConstants.spacing12),

              // Job info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppConstants.spacing4),
                    Text(
                      job.companyName,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppConstants.spacing4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 13,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            job.location,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (job.remote)
                          Container(
                            margin: const EdgeInsets.only(
                              left: AppConstants.spacing8,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.tertiaryContainer,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusSmall,
                              ),
                            ),
                            child: Text(
                              'Remote',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onTertiaryContainer,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Remove bookmark button
              IconButton(
                onPressed: onRemove,
                icon: Icon(
                  Icons.favorite_rounded,
                  color: colorScheme.error,
                  size: 22,
                ),
                tooltip: 'Remove bookmark',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
