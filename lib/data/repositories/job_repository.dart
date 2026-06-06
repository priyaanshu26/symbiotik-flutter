import '../models/job_model.dart';
import '../services/api_service.dart';

/// Repository that owns all job-fetching logic.
///
/// - Calls [ApiService] for raw JSON.
/// - Parses and validates the payload.
/// - Returns a typed [List<JobModel>].
/// - Contains zero UI or state-management code.
class JobRepository {
  JobRepository({required ApiService apiService})
      : _apiService = apiService;

  final ApiService _apiService;

  /// Returns a list of [JobModel] objects from the remote API.
  ///
  /// Propagates [NetworkExceptions] to the caller without swallowing them.
  Future<List<JobModel>> getJobs() async {
    final raw = await _apiService.fetchJobs();
    return _parseJobList(raw);
  }

  // ── Private Helpers ────────────────────────────────────────────────────────

  List<JobModel> _parseJobList(Map<String, dynamic> raw) {
    final dynamic data = raw['data'];
    if (data == null || data is! List) return const [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(JobModel.fromJson)
        .toList();
  }
}
