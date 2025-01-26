import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../injection_container.dart';
import '../auth/domain/repo/auth_repo.dart';
import '../auth/presentation/login/cubit/login_cubit.dart';
import 'widgets/app_bar_home.dart';
import 'widgets/home_content.dart.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(sl.get<AuthRepo>()),
      child: Scaffold(
        appBar: const CustomAppBarHome(),
        body: const SingleChildScrollView(
          child: HomeContent(),
        ),
      ),
    );
  }
}
