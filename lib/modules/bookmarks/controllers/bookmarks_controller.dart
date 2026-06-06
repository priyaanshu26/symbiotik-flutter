import 'package:get/get.dart';

import '../../../data/models/job_model.dart';
import '../../../modules/dashboard/controllers/dashboard_controller.dart';

/// Controller for the Bookmarks screen.
///
/// Reads bookmark slugs from [DashboardController] (already in memory)
/// and exposes the full [JobModel] list for bookmarked jobs.
class BookmarksController extends GetxController {
  // DashboardController is already registered — find it directly.
  final DashboardController _dash = Get.find<DashboardController>();

  /// Reactive list of bookmarked [JobModel] objects.
  /// Derived from [DashboardController.bookmarks] (slugs) and [DashboardController.jobs].
  RxList<JobModel> get bookmarkedJobs {
    final slugs = _dash.bookmarks;
    final allJobs = _dash.jobs;
    return allJobs
        .where((job) => slugs.contains(job.slug))
        .toList()
        .obs;
  }

  /// Delegate bookmark toggle to [DashboardController] so state stays in one place.
  void toggleBookmark(String slug) => _dash.toggleBookmark(slug);

  /// Convenience predicate for the card widget.
  bool isBookmarked(String slug) => _dash.isBookmarked(slug);
}
