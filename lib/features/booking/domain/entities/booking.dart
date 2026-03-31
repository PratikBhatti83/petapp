import 'package:equatable/equatable.dart';

/// Represents a confirmed pet-service booking.
class Booking extends Equatable {
  final String id;
  final String serviceName;
  final DateTime date;
  final String timeSlot;
  final String petType;
  final String address;
  final String notes;
  final double price;

  const Booking({
    required this.id,
    required this.serviceName,
    required this.date,
    required this.timeSlot,
    required this.petType,
    required this.address,
    required this.notes,
    required this.price,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'serviceName': serviceName,
        'date': date.toIso8601String(),
        'timeSlot': timeSlot,
        'petType': petType,
        'address': address,
        'notes': notes,
        'price': price,
      };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as String,
        serviceName: json['serviceName'] as String,
        date: DateTime.parse(json['date'] as String),
        timeSlot: json['timeSlot'] as String,
        petType: json['petType'] as String,
        address: json['address'] as String,
        notes: json['notes'] as String,
        price: (json['price'] as num).toDouble(),
      );

  @override
  List<Object?> get props =>
      [id, serviceName, date, timeSlot, petType, address, notes, price];
}
