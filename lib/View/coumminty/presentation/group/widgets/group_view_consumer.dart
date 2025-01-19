import 'package:city_talks/View/coumminty/presentation/group/group_cubit/group_cubit.dart';
import 'package:city_talks/View/coumminty/presentation/group/widgets/group_body_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../widget/failure_snack_bar.dart';
import '../../../../../widget/loading_widget.dart';
import '../../../../../widget/progress_hub_wrapper.dart';
import '../../chat/cubit/chats_cubit.dart';

class GroupViewConsumer extends StatelessWidget {
  const GroupViewConsumer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupCubit, GroupState>(listener: (context, state) {
      if (state is GroupError) {
        ScaffoldMessenger.of(context).showSnackBar(
          FailureSnackBar(
              context: context, title: "Failure", message: state.message),
        );
      }
    }, builder: (context, state) {
      if (state is GroupsLoaded) {
        return ProgressHUDWrapper(
            inAsyncCall: state is GroupLoading,
            child: GroupBodyView(groups: state.groups));
      } else {
        return const Center(child: LoadingWidget());
      }
    });
  }
}
