import 'package:equatable/equatable.dart';

class PetProfile extends Equatable {
  final String id;
  final String name;
  final String type;
  final String breed;
  final int age;

  const PetProfile({
    required this.id,
    required this.name,
    required this.type,
    required this.breed,
    required this.age,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'breed': breed,
        'age': age,
      };

  factory PetProfile.fromJson(Map<String, dynamic> json) => PetProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        breed: json['breed'] as String,
        age: json['age'] as int,
      );

  @override
  List<Object?> get props => [id, name, type, breed, age];
}
