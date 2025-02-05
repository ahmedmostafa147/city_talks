import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'View/auth/data/repos/auth_repo_impl.dart';
import 'View/auth/domain/repo/auth_repo.dart';
import 'View/coumminty/data/model/chat_model.dart';
import 'View/coumminty/data/model/group_message_model.dart';
import 'View/coumminty/data/model/group_model.dart';
import 'View/coumminty/data/model/message_model.dart';
import 'View/coumminty/data/model/message_status_adapter.dart';
import 'View/coumminty/data/model/message_type_adapter.dart';
import 'View/coumminty/data/repos/chat_repo_impl.dart';
import 'View/coumminty/data/repos/group_messages_repo.dart';
import 'View/coumminty/data/repos/group_repo_impl.dart';
import 'View/coumminty/data/repos/message_repo_impl.dart';
import 'View/coumminty/data/source/chat_local_data_source.dart';
import 'View/coumminty/data/source/message_local_data_source.dart';
import 'View/coumminty/domain/repo/comunity_repo.dart';
import 'View/coumminty/domain/repo/group_repo.dart';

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

final sl = GetIt.instance;

Future<void> init() async {
  // Initializing SharedPreferences
  await _initSharedPreferences();

  // Initializing Firebase Instances
  _initFirebaseInstances();

  // Initializing Hive
  await _initHive();

  // Registering Utilities
  _registerUtilities();

  // Registering Services
  _registerServices();

  // Registering Repositories
  _registerRepositories();
}

// Shared Preferences Initialization
Future<void> _initSharedPreferences() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
}

// Firebase Instances Initialization
void _initFirebaseInstances() {
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
}

// Hive Initialization
Future<void> _initHive() async {
  await Hive.initFlutter();

  // Register Adapters
  Hive.registerAdapter(MessageModelAdapter());
  Hive.registerAdapter(ChatModelAdapter());
  Hive.registerAdapter(GroupModelAdapter());
  Hive.registerAdapter(GroupMessageModelAdapter());
  Hive.registerAdapter(MessageTypeAdapter());
  Hive.registerAdapter(MessageStatusAdapter());

  // Open Boxes
  final messageBox = await Hive.openBox<MessageModel>('messages');
  final chatBox = await Hive.openBox<ChatModel>('chats');

  await Hive.openBox<ChatModel>('chats');
  await Hive.openBox<GroupModel>('groups');
  await Hive.openBox<GroupMessageModel>('group_messages');

  sl.registerLazySingleton(() => MessageLocalDataSource(messageBox));
  sl.registerLazySingleton(() => ChatLocalDataSource(chatBox));
}

// Utilities Registration
void _registerUtilities() {
  sl.registerLazySingleton(() => AppCache(sl<SharedPreferences>()));
}

// Services Registration
void _registerServices() {
  sl.registerLazySingleton<FirebaseAuthService>(
      () => FirebaseAuthService(FirebaseAuth.instance));
  sl.registerLazySingleton<ChatService>(() => ChatFirestore());
  sl.registerLazySingleton<MessageService>(() => MessageFirestore());
  sl.registerLazySingleton<GroupService>(() => GroupFirestore());
  sl.registerLazySingleton<GroupMessageService>(() => GroupMessageFirestore());
}

// Repositories Registration
void _registerRepositories() {
  sl.registerLazySingleton<AuthRepo>(() => AuthRepoImpl(
        firebaseAuthService: sl<FirebaseAuthService>(),
      ));
  sl.registerLazySingleton<IChatRepository>(() => ChatRepoImpl(
        sl<ChatService>(),
        sl<ChatLocalDataSource>(),
      ));
  sl.registerLazySingleton<IMessageRepository>(() => MessageRepoImpl(
        sl<MessageService>(),
        sl<ChatService>(),
        sl<MessageLocalDataSource>(),
      ));
  sl.registerLazySingleton<IGroupRepository>(() => GroupRepositoryImpl(
        sl<GroupService>(),
      ));
  sl.registerLazySingleton<IGroupMessageRepository>(() => GroupMessagesRepoImpl(
        sl<GroupMessageService>(),
      ));
}
