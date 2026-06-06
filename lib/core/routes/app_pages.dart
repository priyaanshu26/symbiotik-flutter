import 'package:get/get.dart';

import '../../modules/bookmarks/bindings/bookmarks_binding.dart';
import '../../modules/bookmarks/views/bookmarks_view.dart';
import '../../modules/dashboard/bindings/dashboard_binding.dart';
import '../../modules/dashboard/views/dashboard_view.dart';
import '../../modules/job_detail/bindings/job_detail_binding.dart';
import '../../modules/job_detail/views/job_detail_view.dart';
import 'app_routes.dart';

/// Central route registry wiring [AppRoutes] strings to views and bindings.
abstract class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.jobDetail,
      page: () => const JobDetailView(),
      binding: JobDetailBinding(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: AppRoutes.bookmarks,
      page: () => const BookmarksView(),
      binding: BookmarksBinding(),
      transition: Transition.cupertino,
    ),
  ];
}
