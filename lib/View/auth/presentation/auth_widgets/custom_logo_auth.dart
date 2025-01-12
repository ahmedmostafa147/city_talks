import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

import '../../../../Core/utils/constants/images.dart';

class AuthHeader extends StatelessWidget {
  final String title;

  final String greetingMessage;
  final bool showLogo;

  const AuthHeader({
    Key? key,
    required this.title,
    required this.greetingMessage,
    this.showLogo = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLogo) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const _CustomLogoAuth(),
              Text(greetingMessage,
                  style: AppTextStyles.bodyLarge().copyWith(
                    fontFamily: AppTextStyles.mano,
                  )),
            ],
          ),
          SizedBox(height: 20.h),
        ],
        Text(title,
            style: AppTextStyles.h2().copyWith(
                color: AppColors.primary,
                fontFamily: AppTextStyles.blaka,
                fontSize: 30.sp)),
      ],
    );
  }
}

class _CustomLogoAuth extends StatelessWidget {
  const _CustomLogoAuth({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70.w,
      height: 70.h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white70,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Image.asset(
        Assets.imagesLogo,
        fit: BoxFit.fill,
      ),
    );
  }
}
