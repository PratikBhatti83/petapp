import 'package:equatable/equatable.dart';

import '../../domain/entities/booking.dart';

enum BookingStatus { initial, submitting, confirmed, error }

class BookingState extends Equatable {
  final DateTime? selectedDate;
  final String? selectedTimeSlot;
  final String? selectedPetType;
  final String address;
  final String notes;
  final BookingStatus status;
  final Booking? confirmedBooking;
  final String? errorMessage;

  const BookingState({
    this.selectedDate,
    this.selectedTimeSlot,
    this.selectedPetType,
    this.address = '',
    this.notes = '',
    this.status = BookingStatus.initial,
    this.confirmedBooking,
    this.errorMessage,
  });

  bool get isFormValid =>
      selectedDate != null &&
      selectedTimeSlot != null &&
      selectedPetType != null &&
      address.trim().isNotEmpty;

  BookingState copyWith({
    DateTime? selectedDate,
    String? selectedTimeSlot,
    String? selectedPetType,
    String? address,
    String? notes,
    BookingStatus? status,
    Booking? confirmedBooking,
    String? errorMessage,
  }) {
    return BookingState(
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTimeSlot: selectedTimeSlot ?? this.selectedTimeSlot,
      selectedPetType: selectedPetType ?? this.selectedPetType,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      confirmedBooking: confirmedBooking ?? this.confirmedBooking,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        selectedDate,
        selectedTimeSlot,
        selectedPetType,
        address,
        notes,
        status,
        confirmedBooking,
        errorMessage,
      ];
}
