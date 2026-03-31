import 'package:dio/dio.dart';

import '../../domain/entities/pet_service.dart';
import '../../domain/repositories/service_repository.dart';
import '../datasources/service_remote_datasource.dart';

class ServiceRepositoryImpl implements ServiceRepository {
  final ServiceRemoteDatasource _remoteDatasource;

  ServiceRepositoryImpl(this._remoteDatasource);

  @override
  Future<List<PetService>> getServices() async {
    try {
      final raw = await _remoteDatasource.fetchServices();

      return raw
          .map(
            (json) => PetService(
              id: json['id'] as String,
              name: json['name'] as String,
              description: json['description'] as String,
              details: json['details'] as String,
              price: (json['price'] as num).toDouble(),
              duration: json['duration'] as String,
              rating: (json['rating'] as num).toDouble(),
              reviewCount: json['reviewCount'] as int,
            ),
          )
          .toList();
    } on DioException catch (e) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw Exception('Connection timed out. Please check your internet.');
        case DioExceptionType.badResponse:
          throw Exception(
            'Server error (${e.response?.statusCode}). Please try again later.',
          );
        case DioExceptionType.connectionError:
          throw Exception('No internet connection.');
        default:
          throw Exception('Something went wrong. Please try again.');
      }
    }
  }
}
