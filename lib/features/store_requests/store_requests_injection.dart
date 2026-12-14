import '../../config/env/app_env.dart';
import '../../injection_container.dart';
import 'data/datasources/store_requests_remote_data_source.dart';
import 'data/repos/store_requests_repository_impl.dart';
import 'domain/repos/store_requests_repository.dart';
import 'presentation/cubit/request/store_request_cubit.dart';
import 'presentation/cubit/requests/store_requests_cubit.dart';

/// Cubits are factories, provided at their routes.
Future<void> initStoreRequestsFeatureInjection() async {
  /// Cubits
  ServiceLocator.instance
    ..registerFactory<StoreRequestsCubit>(
      () => StoreRequestsCubit(repository: ServiceLocator.instance()),
    )
    ..registerFactory<StoreRequestCubit>(
      () => StoreRequestCubit(repository: ServiceLocator.instance()),
    );

  /// Repository
  ServiceLocator.instance.registerLazySingleton<StoreRequestsRepository>(
    () => StoreRequestsRepositoryImpl(remote: ServiceLocator.instance()),
  );

  /// DataSource
  ServiceLocator.instance.registerLazySingleton<StoreRequestsRemoteDataSource>(
    () => StoreRequestsRemoteDataSourceImpl(
      client: ServiceLocator.instance(),
      baseUrl: AppEnv.baseUrl,
    ),
  );
}
