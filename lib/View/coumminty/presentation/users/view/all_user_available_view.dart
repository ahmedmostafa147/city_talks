import 'package:city_talks/View/coumminty/presentation/users/widgets/all_user_available_consumer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../injection_container.dart';
import '../../../domain/repo/comunity_repo.dart';
import '../../chat/cubit/chats_cubit.dart';
import '../widgets/all_user_avalible_body.dart'; // استيراد AllUserAvailableBody

class AllUserAvailableView extends StatelessWidget {
  const AllUserAvailableView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatCubit(
        chatRepository: sl<ChatRepository>(),
        firebaseAuthService: sl<FirebaseAuthService>(),
      )..loadUsersWithoutChat(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("All Users Available"),
        ),
        body:
            const AllUserAvailableConsumer(), // استخدام AllUserAvailableConsumer
      ),
    );
  }
}
