import 'package:city_talks/View/coumminty/presentation/users/widgets/all_user_available_consumer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../injection_container.dart';
import '../../../domain/repo/comunity_repo.dart';
import '../../chat/cubit/chats_cubit.dart';
import '../cubit/users_availables_cubit.dart';

class AllUserAvailableView extends StatelessWidget {
  const AllUserAvailableView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => UsersAvailablesCubit(
        iChatRepository: sl<IChatRepository>(),
        firebaseAuthService: sl<FirebaseAuthService>(),
      ),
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
