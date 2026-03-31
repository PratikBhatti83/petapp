import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/booking.dart';
import 'booking_event.dart';
import 'booking_state.dart';

/// Manages booking form state and submission.
class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc() : super(const BookingState()) {
    on<DateSelected>(_onDateSelected);
    on<TimeSlotSelected>(_onTimeSlotSelected);
    on<PetTypeSelected>(_onPetTypeSelected);
    on<AddressChanged>(_onAddressChanged);
    on<NotesChanged>(_onNotesChanged);
    on<BookingSubmitted>(_onBookingSubmitted);
    on<BookingReset>(_onBookingReset);
  }

  void _onDateSelected(DateSelected event, Emitter<BookingState> emit) {
    emit(state.copyWith(selectedDate: event.date));
  }

  void _onTimeSlotSelected(TimeSlotSelected event, Emitter<BookingState> emit) {
    emit(state.copyWith(selectedTimeSlot: event.timeSlot));
  }

  void _onPetTypeSelected(PetTypeSelected event, Emitter<BookingState> emit) {
    emit(state.copyWith(selectedPetType: event.petType));
  }

  void _onAddressChanged(AddressChanged event, Emitter<BookingState> emit) {
    emit(state.copyWith(address: event.address));
  }

  void _onNotesChanged(NotesChanged event, Emitter<BookingState> emit) {
    emit(state.copyWith(notes: event.notes));
  }

  Future<void> _onBookingSubmitted(
    BookingSubmitted event,
    Emitter<BookingState> emit,
  ) async {
    emit(state.copyWith(status: BookingStatus.submitting));

    // Simulate API call for booking confirmation
    await Future.delayed(const Duration(milliseconds: 1200));

    try {
      final booking = Booking(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        serviceName: event.service.name,
        date: state.selectedDate!,
        timeSlot: state.selectedTimeSlot!,
        petType: state.selectedPetType!,
        address: state.address.trim(),
        notes: state.notes.trim(),
        price: event.service.price,
      );

      emit(state.copyWith(
        status: BookingStatus.confirmed,
        confirmedBooking: booking,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: BookingStatus.error,
        errorMessage: 'Booking failed. Please try again.',
      ));
    }
  }

  void _onBookingReset(BookingReset event, Emitter<BookingState> emit) {
    emit(const BookingState());
  }
}
