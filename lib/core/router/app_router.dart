import 'package:city_talks/View/coumminty/domain/entities/group_entity.dart';
import 'package:city_talks/View/coumminty/presentation/widgets/group_messages/group_message.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../View/Favorite/favorite.dart';
import '../../View/Home/home.dart';
import '../../View/Plan/plan.dart';
import '../../View/Profile/Information%20Screen.dart';
import '../../View/Search/home_search.dart';
import '../../View/Search/result_search.dart';
import '../../View/Splash/splash_screen.dart';
import '../../View/auth/domain/entites/auth_user_entites.dart';
import '../../View/auth/presentation/login/view/login.dart';
import '../../View/auth/presentation/register/view/register.dart';
import '../../View/coumminty/domain/entities/chat_entity.dart';
import '../../View/coumminty/presentation/chat/widgets/all_user_available_view.dart';
import '../../View/coumminty/presentation/chat/view/chats_view.dart';
import '../../View/coumminty/presentation/group/view/add_member.dart';
import '../../View/coumminty/presentation/group/view/create_group.dart';
import '../../View/coumminty/presentation/mester/view/community_view.dart';
import '../../View/coumminty/presentation/messages/view/messages.dart';
import '../../injection_container.dart';
import '../../widget/bottom_navigation_bar.dart';
import '../services/firebase_auth_service.dart';
import '../utils/functions.dart';

class AppRouter {
  // Constants for route paths
  static const String splash = "/";
  static const String register = "/register";
  static const String login = "/login";
  static const String bottomNavBar = "/bottomNavBar";
  static const String home = "/home";
  static const String searchView = "/search";
  static const String resultSearch = "/resultSearch";
  static const String plan = "/plan";
  static const String favorites = "/favorites";
  static const String profile = "/profile";
  static const String community = "/community";
  static const String chat = "/chat";
  static const String messages = "/messages";
  static const String allUserAvailable = "/allUserAvailable";
  static const String messagesView = "/messagesView";
  static const String chatView = "/chatView";
  static const String createGroupScreen = "/createGroupScreen";
  static const String selectMembersScreen = "/selectMembersScreen";
  static const String groupMessageScreen = "/groupMessageScreen";

  // GoRouter configuration
  static final GoRouter router = GoRouter(
    initialLocation: splash,
    routes: [
      // Splash Screen
      GoRoute(
        path: splash,
        builder: (context, state) => MyCustomSplashScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: register,
        builder: (context, state) => RegisterView(),
      ),
      GoRoute(
        path: login,
        builder: (context, state) => LoginView(),
      ),

      GoRoute(
        path: bottomNavBar,
        builder: (context, state) => const NavBar(),
      ),
// Main App Routes
      GoRoute(
        path: home,
        builder: (context, state) => const HomeView(),
      ),
      GoRoute(
        path: searchView,
        builder: (context, state) => SearchView(),
      ),
      GoRoute(
        path: plan,
        builder: (context, state) => const Plan(),
      ),
      GoRoute(
        path: favorites,
        builder: (context, state) => FavoritesView(),
      ),
      GoRoute(
        path: profile,
        builder: (context, state) => Profile(),
      ),
      // Search Routes
      GoRoute(
        path: resultSearch,
        builder: (context, state) => const ResultSearch(),
      ),
      GoRoute(
        path: community,
        builder: (context, state) => CommunityView(),
      ),
      GoRoute(
        path: chat,
        builder: (context, state) => ChatsView(),
      ),
      GoRoute(
        path: allUserAvailable,
        builder: (context, state) => AllUserAvailableView(),
      ),
      GoRoute(
        path: createGroupScreen,
        builder: (context, state) => CreateGroupScreen(),
      ),

      GoRoute(
        path: '/messagesView',
        builder: (context, state) {
          final extra = state.extra;

          if (extra is Map<String, dynamic>) {
            // الحالة الأولى: تم تمرير Map يحتوي على user و chatEntity
            final user = extra['user'] as AuthUserEntites;
            final chatEntity = extra['chatEntity'] as ChatEntity;
            return MessagesView(
              user: user,
              chatEntity: chatEntity,
            );
          } else if (extra is AuthUserEntites) {
            // الحالة الثانية: تم تمرير user فقط
            final user = extra;
            return MessagesView(
              user: user,
              chatEntity: ChatEntity(
                chatId: createChatId(
                    sl<FirebaseAuthService>().getCurrentUser()!.uid, user.uId),
                participants: [
                  user.uId,
                  sl<FirebaseAuthService>().getCurrentUser()!.uid
                ],
                createdAt: DateTime.now(),
                lastMessage: null
              ),
            );
          } else {
            // حالة الخطأ: بيانات غير صالحة
            return Scaffold(
              body: Center(child: Text('Error: Invalid data')),
            );
          }
        },
      ),
      GoRoute(
        path: selectMembersScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, String>;

          // استخراج القيم من الـ Map
          final groupName = extra['name'];
          final groupDescription = extra['description'];

          // التأكد من أن القيم ليست null
          if (groupName == null || groupDescription == null) {
            throw Exception('Group name or description is missing');
          }

          return SelectMembersScreen(
            groupName: groupName,
            groupDescription: groupDescription,
          );
        },
      ),
      GoRoute(
        path: groupMessageScreen,
        builder: (context, state) {
          final groupEntity = state.extra as GroupEntity;
          return GroupMessageView(groupEntity: groupEntity);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('No route defined for ${state.uri.toString()}'),
      ),
    ),
  );
}
