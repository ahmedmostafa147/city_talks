import 'package:city_talks/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_text_styles.dart'; // تأكد من استيراد AppTextStyles
import '../../../../../core/utils/functions.dart';
import '../../../../auth/domain/entites/auth_user_entites.dart';
import '../../../domain/entities/chat_entity.dart';

class ChatTile extends StatelessWidget {
  const ChatTile({
    super.key,
    required this.onTap,
    required this.user,
    required this.chat,
  });

  final AuthUserEntites user;
  final ChatEntity chat;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Card(
        margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        elevation: 2, // ظل للكارد
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.all(12.r),
            child: Row(
              children: [
                // الصورة
                CircleAvatar(
                  radius: 30.r, // تكبير حجم الصورة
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
                      Text(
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
                    ],
                  ),
                ),
                SizedBox(width: 12.w),

                Text(
                  chat.lastMessage != null
                      ? formatMessageTime(chat.lastMessage!.timestamp)
                      : '',
                  style: AppTextStyles.bodyLarge()
                      .copyWith(fontSize: 15.sp, color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
