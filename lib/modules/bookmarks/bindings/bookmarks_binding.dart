import 'package:get/get.dart';

import '../controllers/bookmarks_controller.dart';

/// Binding for the Bookmarks module.
///
/// [DashboardController] is already registered by [DashboardBinding]
/// and persists for the app lifetime — we just need [BookmarksController].
class BookmarksBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BookmarksController>(() => BookmarksController());
  }
}
