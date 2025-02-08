// chat_tile.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:city_talks/core/theme/app_colors.dart';
import 'package:city_talks/core/theme/app_text_styles.dart';
import 'package:city_talks/core/utils/functions.dart';
import '../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../domain/entities/chat_entity.dart';
import '../../widgets/message_status_helper.dart';
import '../messages/cubit/messages_cubit.dart';

class ChatTile extends StatelessWidget {
  final AuthUserEntites user;
  final ChatEntity chat;
  final void Function() onTap;

  const ChatTile({
    Key? key,
    required this.user,
    required this.chat,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    context.read<MessagesCubit>().loadUnreadMessagesCount(chat.chatId);

    return BlocBuilder<MessagesCubit, MessagesState>(
      builder: (context, state) {
        final unreadCount =
            (state is UnreadMessagesCountLoaded) ? state.unreadCount : 0;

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
                context.read<MessagesCubit>().markMessagesAsRead(chat.chatId);
                onTap();
              },
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.all(12.r),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30.r,
                      backgroundImage: user.imageUrl != null
                          ? NetworkImage(user.imageUrl!)
                          : null,
                      child: user.imageUrl == null
                          ? Text(
                              user.name[0],
                              style: AppTextStyles.h1().copyWith(
                                fontSize: 20.sp,
                                color: Colors.white,
                              ),
                            )
                          : null,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: AppTextStyles.h1().copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Row(
                            children: [
                              if (chat.lastMessage != null)
                                MessageStatusIcon(
                                  iconColor: AppColors.primary,
                                  status: chat.lastMessage!.status,
                                ),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: Text(
                                  chat.lastMessage != null
                                      ? chat.lastMessage!.content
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
                          chat.lastMessage != null
                              ? formatMessageTime(chat.lastMessage!.timestamp)
                              : '',
                          style: AppTextStyles.bodyLarge().copyWith(
                              fontSize: 15.sp, color: AppColors.primary),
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
    );
  }
}
