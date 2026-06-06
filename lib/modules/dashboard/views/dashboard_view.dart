import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../../shared/widgets/search_bar_widget.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/job_card.dart';

/// Dashboard screen — the app's root route.
///
/// Uses [Obx] for fine-grained reactive rebuilds: only the widgets that
/// observe a changed [Rx] variable rebuild, never the entire scaffold.
class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final textController = TextEditingController();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            snap: true,
            expandedHeight: 0,
            title: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Job',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: colorScheme.onSurface,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  TextSpan(
                    text: 'Sphere',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: colorScheme.primary,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              Obx(() {
                final bookmarkCount = controller.bookmarks.length;
                return Stack(
                  alignment: Alignment.topRight,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.favorite_rounded),
                      tooltip: 'Saved Jobs',
                      onPressed: () => Get.toNamed(AppRoutes.bookmarks),
                    ),
                    if (bookmarkCount > 0)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: colorScheme.error,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              bookmarkCount > 9 ? '9+' : '$bookmarkCount',
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),
              const SizedBox(width: AppConstants.spacing8),
            ],
          ),
        ],
        body: Column(
          children: [
            // ── Search Bar ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacing16,
                AppConstants.spacing8,
                AppConstants.spacing16,
                AppConstants.spacing8,
              ),
              child: SearchBarWidget(
                controller: textController,
                onChanged: controller.onSearchChanged,
                onClear: controller.clearSearch,
              ),
            ),

            // ── Results Count ───────────────────────────────────────────
            Obx(() {
              if (controller.isLoading.value || controller.hasError.value) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacing16,
                  vertical: AppConstants.spacing4,
                ),
                child: Row(
                  children: [
                    Text(
                      '${controller.filteredJobs.length} jobs found',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              );
            }),

            // ── Body Content ────────────────────────────────────────────
            Expanded(
              child: Obx(() {
                // Loading state
                if (controller.isLoading.value) {
                  return const LoadingView();
                }

                // Error state
                if (controller.hasError.value) {
                  return ErrorView(
                    message: controller.errorMessage.value,
                    onRetry: controller.retry,
                  );
                }

                // Empty state
                if (controller.filteredJobs.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: controller.refreshJobs,
                    child: ListView(
                      children: const [
                        SizedBox(height: 120),
                        EmptyView(),
                      ],
                    ),
                  );
                }

                // Job list
                return RefreshIndicator(
                  onRefresh: controller.refreshJobs,
                  color: colorScheme.primary,
                  backgroundColor: colorScheme.surface,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacing16,
                      vertical: AppConstants.spacing8,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: controller.filteredJobs.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppConstants.spacing12),
                    itemBuilder: (context, index) {
                      final job = controller.filteredJobs[index];
                      return JobCard(
                        job: job,
                        controller: controller,
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
