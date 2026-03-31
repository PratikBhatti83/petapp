import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/booking/presentation/bloc/booking_bloc.dart';
import '../../features/history/presentation/bloc/history_cubit.dart';
import '../../features/pets/presentation/bloc/pets_cubit.dart';
import '../../features/services/data/datasources/service_remote_datasource.dart';
import '../../features/services/data/repositories/service_repository_impl.dart';
import '../../features/services/domain/repositories/service_repository.dart';
import '../../features/services/presentation/bloc/services_bloc.dart';
import '../../features/wallet/presentation/bloc/wallet_cubit.dart';
import '../network/api_client.dart';
import '../theme/theme_cubit.dart';

final getIt = GetIt.instance;

void setupDependencies(SharedPreferences prefs) {
  // Local storage
  getIt.registerLazySingleton(() => prefs);

  // Network
  getIt.registerLazySingleton(() => ApiClient());

  // Data sources
  getIt.registerLazySingleton(
    () => ServiceRemoteDatasource(getIt<ApiClient>().dio),
  );

  // Repositories
  getIt.registerLazySingleton<ServiceRepository>(
    () => ServiceRepositoryImpl(getIt<ServiceRemoteDatasource>()),
  );

  // Global cubits — singletons, state persisted via SharedPreferences
  getIt.registerLazySingleton(() => ThemeCubit(getIt<SharedPreferences>()));
  getIt.registerLazySingleton(() => WalletCubit(getIt<SharedPreferences>()));
  getIt.registerLazySingleton(() => HistoryCubit(getIt<SharedPreferences>()));
  getIt.registerLazySingleton(() => PetsCubit(getIt<SharedPreferences>()));

  // BLoCs — factory (fresh per screen)
  getIt.registerFactory(() => ServicesBloc(getIt<ServiceRepository>()));
  getIt.registerFactory(() => BookingBloc());
}
