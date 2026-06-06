import 'package:get/get.dart';

import '../../../data/repositories/job_repository.dart';
import '../../../data/services/api_service.dart';
import '../../../core/network/dio_client.dart';
import '../controllers/dashboard_controller.dart';

/// Dependency injection binding for the Dashboard module.
///
/// Using [Get.lazyPut] ensures dependencies are created only when the
/// route is first accessed, and disposed when the route is popped.
class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiService>(
      () => ApiService(client: DioClient.instance),
    );

    Get.lazyPut<JobRepository>(
      () => JobRepository(apiService: Get.find<ApiService>()),
    );

    Get.lazyPut<DashboardController>(
      () => DashboardController(
        jobRepository: Get.find<JobRepository>(),
      ),
    );
  }
}
