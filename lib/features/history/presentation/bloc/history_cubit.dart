import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../booking/domain/entities/booking.dart';

class HistoryState extends Equatable {
  final List<Booking> bookings;

  const HistoryState({this.bookings = const []});

  @override
  List<Object?> get props => [bookings];
}

/// Stores confirmed bookings with persistence.
class HistoryCubit extends Cubit<HistoryState> {
  final SharedPreferences _prefs;
  static const _key = 'booking_history';

  HistoryCubit(this._prefs) : super(const HistoryState()) {
    _load();
  }

  void _load() {
    final json = _prefs.getString(_key);
    if (json != null) {
      final list = (jsonDecode(json) as List)
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(HistoryState(bookings: list));
    }
  }

  void _save(List<Booking> bookings) {
    _prefs.setString(
        _key, jsonEncode(bookings.map((b) => b.toJson()).toList()));
  }

  void addBooking(Booking booking) {
    final updated = [booking, ...state.bookings];
    emit(HistoryState(bookings: updated));
    _save(updated);
  }
}
