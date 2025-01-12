import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';

class RegisterPrompt extends StatelessWidget {
  final VoidCallback? onPressed;
  final String textAnAccount;
  final String textloginOrRegister;
  const RegisterPrompt(
      {super.key,
      required this.onPressed,
      required this.textAnAccount,
      required this.textloginOrRegister});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: "Register",
      button: true,
      child: Padding(
        padding: EdgeInsets.all(8.0),
        child: InkWell(
          onTap: () {
            onPressed!();
          },
          splashColor: AppColors.primary.withOpacity(0.1),
          highlightColor: AppColors.primary.withOpacity(0.2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                textAnAccount,
                style: AppTextStyles.h3().copyWith(
                  fontFamily: AppTextStyles.mano,
                  fontSize: 16.sp,
                ),
              ),
              SizedBox(width: 5),
              Text(
                textloginOrRegister,
                style: AppTextStyles.h3().copyWith(
                  fontFamily: AppTextStyles.blaka,
                  fontSize: 16.sp,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
