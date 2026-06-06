import 'package:dio/dio.dart';

import '../../core/constants/app_constants.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/network_exceptions.dart';

/// Raw HTTP communication layer. Returns decoded [Map] responses and throws
/// typed [NetworkExceptions] on failure — no model parsing happens here.
class ApiService {
  ApiService({DioClient? client}) : _client = client ?? DioClient.instance;

  final DioClient _client;

  /// Fetches the raw job-board JSON response from Arbeitnow.
  ///
  /// Throws [NetworkExceptions] on any failure.
  Future<Map<String, dynamic>> fetchJobs() async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        AppConstants.jobsEndpoint,
      );

      final data = response.data;
      if (data == null) {
        throw const UnknownException('Empty response from server.');
      }

      return data;
    } on DioException catch (e) {
      // The error interceptor has already wrapped this into a NetworkException.
      final wrapped = e.error;
      if (wrapped is NetworkExceptions) throw wrapped;
      throw NetworkExceptions.fromDioException(e);
    }
  }
}
