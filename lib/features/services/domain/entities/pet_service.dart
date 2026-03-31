import 'package:equatable/equatable.dart';

/// Domain entity representing a pet service offered by Conbun.
class PetService extends Equatable {
  final String id;
  final String name;
  final String description;
  final String details;
  final double price;
  final String duration;
  final double rating;
  final int reviewCount;

  const PetService({
    required this.id,
    required this.name,
    required this.description,
    required this.details,
    required this.price,
    required this.duration,
    required this.rating,
    required this.reviewCount,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        details,
        price,
        duration,
        rating,
        reviewCount,
      ];
}
