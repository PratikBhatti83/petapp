import 'package:equatable/equatable.dart';

sealed class ServicesEvent extends Equatable {
  const ServicesEvent();

  @override
  List<Object?> get props => [];
}

/// Triggers fetching the list of available pet services.
final class LoadServices extends ServicesEvent {}
