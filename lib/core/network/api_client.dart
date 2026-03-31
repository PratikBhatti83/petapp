import 'package:dio/dio.dart';

/// Configures the Dio HTTP client for all API calls.
///
/// Currently pointed at a hosted mock API (jsonblob.com).
/// In production, swap [baseUrl] to the real backend URL.
class ApiClient {
  final Dio dio;

  ApiClient({
    String baseUrl = 'https://jsonblob.com/api',
  }) : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );
}
