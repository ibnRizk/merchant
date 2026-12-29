import '../../injection_container.dart';
import 'data/datasources/order_chat_remote_data_source.dart';
import 'data/repos/order_chat_repository_impl.dart';
import 'domain/repos/order_chat_repository.dart';
import 'presentation/cubit/chat_unread/chat_unread_cubit.dart';
import 'presentation/cubit/order_chat/order_chat_cubit.dart';

/// Cubits are factories, provided at their routes.
Future<void> initOrderChatFeatureInjection() async {
  /// Cubits
  ServiceLocator.instance
    ..registerFactory<OrderChatCubit>(
      () => OrderChatCubit(repository: ServiceLocator.instance()),
    )
    ..registerFactoryParam<ChatUnreadCubit, int, void>(
      (int orderId, _) => ChatUnreadCubit(
        notifications: ServiceLocator.instance(),
        orderId: orderId,
      ),
    );

  /// Repository
  ServiceLocator.instance.registerLazySingleton<OrderChatRepository>(
    () => OrderChatRepositoryImpl(remote: ServiceLocator.instance()),
  );

  /// DataSource
  ServiceLocator.instance.registerLazySingleton<OrderChatRemoteDataSource>(
    () => OrderChatRemoteDataSourceImpl(client: ServiceLocator.instance()),
  );
}
