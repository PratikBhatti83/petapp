import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/service_repository.dart';
import 'services_event.dart';
import 'services_state.dart';

/// Manages the lifecycle of loading pet services from the API.
class ServicesBloc extends Bloc<ServicesEvent, ServicesState> {
  final ServiceRepository _repository;

  ServicesBloc(this._repository) : super(ServicesInitial()) {
    on<LoadServices>(_onLoadServices);
  }

  Future<void> _onLoadServices(
    LoadServices event,
    Emitter<ServicesState> emit,
  ) async {
    emit(ServicesLoading());
    try {
      final services = await _repository.getServices();
      emit(ServicesLoaded(services));
    } on Exception catch (e) {
      emit(ServicesError(
        e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }
}
