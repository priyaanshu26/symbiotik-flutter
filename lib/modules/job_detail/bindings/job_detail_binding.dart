import 'package:get/get.dart';

import '../controllers/job_detail_controller.dart';

/// Dependency injection binding for the Job Detail module.
class JobDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobDetailController>(() => JobDetailController());
  }
}
