import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/theme/app_text_styles.dart';

class CustomMaterialButton extends StatelessWidget {
  final String buttonText;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? iconColor;

  const CustomMaterialButton({
    super.key,
    required this.buttonText,
    this.onPressed,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: Theme.of(context).primaryColor,
            width: 2,
          ),
        ),
      ),
      child: ListTile(
        visualDensity: VisualDensity(vertical: VisualDensity.minimumDensity),
        leading: Icon(
          size: 30,
          icon,
          color: iconColor,
        ),
        title: Text(buttonText,
            style: AppTextStyles.bodyLarge().copyWith(
                fontSize: 16.sp,
                letterSpacing: 1.5,
                fontFamily: AppTextStyles.play)),
      ),
      onPressed: onPressed,
    );
  }
}
