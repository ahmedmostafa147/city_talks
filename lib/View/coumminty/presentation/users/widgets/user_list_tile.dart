import 'package:city_talks/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_text_styles.dart';
import '../../../../auth/domain/entites/auth_user_entites.dart';

class UserListTile extends StatelessWidget {
  final AuthUserEntites user;

  const UserListTile({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              elevation: 2,
              child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          context.push('/messagesView', extra: user);
        },
        child: Padding(
          padding:  EdgeInsets.all(12.r),
          child:Row(
                    children: [
                      CircleAvatar(
                        radius: 30.r,
                backgroundImage:
                    user.imageUrl != null ? NetworkImage(user.imageUrl!) : null,
                child: user.imageUrl == null
                    ? Text(
                        user.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
              SizedBox(width: 12.w),
              // معلومات المستخدم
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
                      user.email,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              // أيقونة إرسال رسالة
              IconButton(
                icon: const Icon(Icons.message, color: AppColors.primary),
                onPressed: () {
                  context.push('/messagesView', extra: user);
                },
              ),
            ],
          ),
        ),
      ),
            )
    );
  }
}
