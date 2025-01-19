import 'package:city_talks/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/functions.dart';
import '../../../domain/entities/group_entity.dart';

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
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Card(
        margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        elevation: 2,
        child: InkWell(
          onTap: onTap,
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
                      // اسم المجموعة
                      Text(
                        group.name,
                        style: AppTextStyles.h1().copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      // آخر رسالة في المجموعة
                      Text(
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
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                // وقت آخر رسالة
                Text(
                  group.lastMessage != null
                      ? formatMessageTime(group.lastMessage!.timestamp)
                      : '',
                  style: AppTextStyles.bodyLarge().copyWith(
                    fontSize: 15.sp,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
