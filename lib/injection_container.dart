import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'View/auth/data/repos/auth_repo_impl.dart';
import 'View/auth/domain/repo/auth_repo.dart';
import 'View/auth/presentation/login/cubit/login_cubit.dart';
import 'View/coumminty/data/repos/chat_repo_impl.dart';
import 'View/coumminty/data/repos/group_messages_repo.dart';
import 'View/coumminty/data/repos/group_repo_impl.dart';
import 'View/coumminty/data/repos/message_repo_impl.dart';
import 'View/coumminty/domain/repo/comunity_repo.dart';
import 'View/coumminty/domain/repo/group_repo.dart';
import 'View/coumminty/presentation/chat/cubit/chats_cubit.dart';
import 'View/coumminty/presentation/group/group_cubit/group_cubit.dart';
import 'View/coumminty/presentation/group/message_group_cubit/group_messages_cubit.dart';
import 'View/coumminty/presentation/messages/cubit/messages_cubit.dart';
import 'core/lang/language_cubit.dart';
import 'core/services/database_service/chat_service.dart';
import 'core/services/database_service/group_message_service.dart';
import 'core/services/database_service/group_service.dart';
import 'core/services/database_service/message_service.dart';
import 'core/services/firebase_auth_service.dart';
import 'core/services/firestore_service/chat_firestore.dart';
import 'core/services/firestore_service/group_firestore.dart';
import 'core/services/firestore_service/group_message_firestore.dart';
import 'core/services/firestore_service/message_firestore.dart';
import 'core/services/language_cache.dart';
import 'core/theme/cubit/theme_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  sl.registerLazySingleton(() => AppCache(sl<SharedPreferences>()));

  sl.registerLazySingleton<FirebaseAuthService>(
      () => FirebaseAuthService(FirebaseAuth.instance));

  sl.registerLazySingleton<ChatService>(() => ChatFirestore());
  sl.registerLazySingleton<MessageService>(() => MessageFirestore());

  sl.registerLazySingleton<GroupService>(() => GroupFirestore());

  sl.registerLazySingleton<AuthRepo>(() => AuthRepoImpl(
        firebaseAuthService: sl<FirebaseAuthService>(),
      ));

  sl.registerLazySingleton<ChatRepository>(() => ChatRepoImpl(
        sl<ChatService>(),
      ));
  sl.registerLazySingleton<MessageRepository>(
      () => MessageRepoImpl(sl<MessageService>(), sl<ChatService>()));
  sl.registerLazySingleton<GroupRepo>(() => GroupRepositoryImpl(
        sl<GroupService>(),
      ));
  sl.registerLazySingleton<GroupMessageService>(() => GroupMessageFirestore());
  sl.registerLazySingleton<GroupMessageRepo>(() => GroupMessagesRepoImpl(
        sl<GroupMessageService>(),
      ));

  sl.registerFactory(() => ThemeCubit(sl<AppCache>()));
  sl.registerFactory(() => LanguageCubit(sl<AppCache>()));
  sl.registerFactory(() => LoginCubit(sl<AuthRepo>()));

  sl.registerLazySingleton(() => ChatCubit(
        chatRepository: sl<ChatRepository>(),
        firebaseAuthService: sl<FirebaseAuthService>(),
      ));

  sl.registerLazySingleton(() => MessagesCubit(
        messageRepository: sl<MessageRepository>(),
        firebaseAuthService: sl<FirebaseAuthService>(),
      ));

  sl.registerLazySingleton(() => GroupCubit(
        sl<GroupRepo>(),
        sl<FirebaseAuthService>(),
      ));

  sl.registerLazySingleton(() => GroupMessagesCubit(
        groupMessages: sl<GroupMessageRepo>(),
        firebaseAuthService: sl<FirebaseAuthService>(),
      ));
}
