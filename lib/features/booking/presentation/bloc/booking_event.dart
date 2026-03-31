import 'package:equatable/equatable.dart';

import '../../../services/domain/entities/pet_service.dart';

sealed class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => [];
}

final class DateSelected extends BookingEvent {
  final DateTime date;
  const DateSelected(this.date);

  @override
  List<Object?> get props => [date];
}

final class TimeSlotSelected extends BookingEvent {
  final String timeSlot;
  const TimeSlotSelected(this.timeSlot);

  @override
  List<Object?> get props => [timeSlot];
}

final class PetTypeSelected extends BookingEvent {
  final String petType;
  const PetTypeSelected(this.petType);

  @override
  List<Object?> get props => [petType];
}

final class AddressChanged extends BookingEvent {
  final String address;
  const AddressChanged(this.address);

  @override
  List<Object?> get props => [address];
}

final class NotesChanged extends BookingEvent {
  final String notes;
  const NotesChanged(this.notes);

  @override
  List<Object?> get props => [notes];
}

/// Submits the booking with the currently selected form values.
final class BookingSubmitted extends BookingEvent {
  final PetService service;
  const BookingSubmitted(this.service);

  @override
  List<Object?> get props => [service];
}

final class BookingReset extends BookingEvent {}
