import 'package:city_talks/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/functions.dart';
import '../../../../../injection_container.dart';
import '../../../domain/entities/group_entity.dart';
import '../../../domain/repo/group_repo.dart';
import '../../widgets/message_status_helper.dart';
import '../messages/message_group_cubit/group_messages_cubit.dart';

class GroupTile extends StatelessWidget {
  const GroupTile({
    super.key,
    required this.onTap,
    required this.group,
  });

  final GroupEntity group;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GroupMessagesCubit(
        iGroupMessagesRepository: sl<IGroupMessageRepository>(),
        firebaseAuthService: sl<FirebaseAuthService>(),
      )..loadUnreadMessagesCount(group.id),
      child: BlocBuilder<GroupMessagesCubit, GroupMessagesState>(
        builder: (context, state) {
          final unreadCount =
              state is GroupUnreadMessagesCountLoaded ? state.count : 0;

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              elevation: 2,
              child: InkWell(
                onTap: () {
                  context
                      .read<GroupMessagesCubit>()
                      .markMessagesAsRead(group.id);
                  onTap();
                },
                borderRadius: BorderRadius.circular(12.r),
                child: Padding(
                  padding: EdgeInsets.all(12.r),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30.r,
                        child: Text(group.name[0].toUpperCase()),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.name,
                              style: AppTextStyles.h1().copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Row(
                              children: [
                                if (group.lastMessage != null)
                                  MessageStatusIcon(
                                    iconColor: AppColors.primary,
                                    status: group.lastMessage!.status,
                                  ),
                                SizedBox(width: 4.w),
                                Expanded(
                                  child: Text(
                                    group.lastMessage != null
                                        ? group.lastMessage!.content
                                        : 'No messages yet.',
                                    style: AppTextStyles.h2().copyWith(
                                      fontSize: 18.sp,
                                      color: Colors.grey[600],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            group.lastMessage != null
                                ? formatMessageTime(
                                    group.lastMessage!.timestamp)
                                : '',
                            style: AppTextStyles.bodyLarge().copyWith(
                              fontSize: 15.sp,
                              color: AppColors.primary,
                            ),
                          ),
                          if (unreadCount > 0)
                            Container(
                              margin: EdgeInsets.only(top: 4.h),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 6.w, vertical: 2.h),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Text(
                                unreadCount.toString(),
                                style: AppTextStyles.bodyLarge().copyWith(
                                  fontSize: 12.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
