import 'package:dio/dio.dart';

class ServiceRemoteDatasource {
  final Dio _dio;

  /// The blob ID for our hosted mock services JSON.
  static const _servicesBlobId = '019d3ed6-6d3d-7914-b2b2-73358a931b41';

  ServiceRemoteDatasource(this._dio);

  /// GET /jsonBlob/{id} → fetches the list of pet services.
  Future<List<Map<String, dynamic>>> fetchServices() async {
    final response = await _dio.get<List<dynamic>>(
      '/jsonBlob/$_servicesBlobId',
    );

    if (response.data == null || response.data!.isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Empty response body',
      );
    }

    return response.data!.cast<Map<String, dynamic>>();
  }
}
