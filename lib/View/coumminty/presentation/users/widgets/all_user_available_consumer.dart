import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../widget/failure_snack_bar.dart';
import '../../../../../widget/loading_widget.dart';
import '../../../../../widget/progress_hub_wrapper.dart';
import '../../chat/cubit/chats_cubit.dart';
import '../cubit/users_availables_cubit.dart';
import 'all_user_avalible_body.dart';

class AllUserAvailableConsumer extends StatelessWidget {
  const AllUserAvailableConsumer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UsersAvailablesCubit, UsersAvailablesState>(
        listener: (context, state) {
      if (state is UsersAvailablesError) {
        ScaffoldMessenger.of(context).showSnackBar(
          FailureSnackBar(
              context: context, title: "Failure", message: state.errorMessage),
        );
      }
    }, builder: (context, state) {
      if (state is UsersAvailablesLoaded) {
        return ProgressHUDWrapper(
            inAsyncCall: state is UsersAvailablesLoading,
            child: AllUserAvailableBody(users: state.users));
      } else {
        return const Center(child: LoadingWidget());
      }
    });
  }
}
