import 'package:city_talks/View/coumminty/domain/repo/group_repo.dart';
import 'package:city_talks/View/coumminty/presentation/group/cubit/group_cubit.dart';
import 'package:city_talks/View/coumminty/data/repos/group_repo_impl.dart';
import 'package:city_talks/View/coumminty/data/repos/message_repo_impl.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:city_talks/View/auth/presentation/login/cubit/login_cubit.dart';
import 'package:city_talks/View/coumminty/domain/repo/comunity_repo.dart';
import 'package:city_talks/View/coumminty/presentation/messages/cubit/messages_cubit.dart';
import 'package:city_talks/View/coumminty/presentation/chat/cubit/chats_cubit.dart';
import 'package:city_talks/core/services/database_service/group_service.dart';
import 'package:city_talks/core/services/firebase_auth_service.dart';
import 'package:city_talks/core/services/firestore_service/chat_firestore.dart';
import 'package:city_talks/core/services/firestore_service/message_firestore.dart';
import 'package:city_talks/core/services/language_cache.dart';
import 'package:city_talks/core/theme/cubit/theme_cubit.dart';
import 'package:city_talks/core/lang/language_cubit.dart';
import 'package:city_talks/View/auth/data/repos/auth_repo_impl.dart';
import 'package:city_talks/View/auth/domain/repo/auth_repo.dart';
import 'package:city_talks/View/coumminty/data/repos/chat_repo_impl.dart';
import 'package:city_talks/core/services/database_service/chat_service.dart';
import 'package:city_talks/core/services/database_service/message_service.dart';

import 'core/services/firestore_service/group_firestore.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! External Dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  //! Core
  sl.registerLazySingleton(() => AppCache(sl<SharedPreferences>()));

  //! Services
  sl.registerLazySingleton<FirebaseAuthService>(
      () => FirebaseAuthService(FirebaseAuth.instance));

  // Register ChatService and MessageService
  sl.registerLazySingleton<ChatService>(
      () => ChatFirestore(sl<SharedPreferences>()));
  sl.registerLazySingleton<MessageService>(() => MessageFirestore());

  // Register GroupService
  sl.registerLazySingleton<GroupService>(() => GroupFirestore());

  //! Repositories
  sl.registerLazySingleton<AuthRepo>(() => AuthRepoImpl(
        firebaseAuthService: sl<FirebaseAuthService>(),
      ));

  // Register ChatRepoImpl and MessageRepoImpl
  sl.registerLazySingleton<ChatRepository>(
      () => ChatRepoImpl(sl<ChatService>(), sl<SharedPreferences>()));
  sl.registerLazySingleton<MessageRepository>(
      () => MessageRepoImpl(sl<MessageService>(), sl<ChatService>()));
  sl.registerLazySingleton<GroupRepo>(() => GroupRepositoryImpl(
        sl<GroupService>(),
      ));

  //! Cubits/Blocs
  sl.registerFactory(() => ThemeCubit(sl<AppCache>()));
  sl.registerFactory(() => LanguageCubit(sl<AppCache>()));
  sl.registerFactory(() => LoginCubit(sl<AuthRepo>()));

  sl.registerFactory(() {
    return ChatCubit(
      sl<MessageRepository>(),
      sl<ChatRepository>(),
      sl<FirebaseAuthService>(),
    );
  });

  sl.registerFactoryParam<MessagesCubit, String, void>(
    (receiverId, _) => MessagesCubit(
      messageRepository: sl<MessageRepository>(),
      firebaseAuthService: sl<FirebaseAuthService>(),
      receiverId: receiverId,
    ),
  );

  // Register GroupCubit without parameters
  sl.registerFactory(() => GroupCubit(
        sl<GroupRepo>(),
        sl<FirebaseAuthService>(),
      ));
}
