import 'package:get/get.dart';

import '../../../data/models/job_model.dart';

/// Lightweight controller for the job detail screen.
///
/// Receives the [JobModel] via [Get.arguments] so no additional network
/// call is needed — the data is already in memory from the dashboard.
class JobDetailController extends GetxController {
  final Rx<JobModel?> job = Rx<JobModel?>(null);

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is JobModel) {
      job.value = args;
    }
  }
}
