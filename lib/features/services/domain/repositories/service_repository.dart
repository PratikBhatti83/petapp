import '../entities/pet_service.dart';

/// Contract for fetching pet services.
abstract class ServiceRepository {
  Future<List<PetService>> getServices();
}
