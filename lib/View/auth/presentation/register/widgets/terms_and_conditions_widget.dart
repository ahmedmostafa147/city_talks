import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';

class TermsAndConditionsWidget extends StatefulWidget {
  final Function(bool? value) onChanged;

  const TermsAndConditionsWidget({super.key, required this.onChanged});

  @override
  State<TermsAndConditionsWidget> createState() =>
      _TermsAndConditionsWidgetState();
}

class _TermsAndConditionsWidgetState extends State<TermsAndConditionsWidget> {
  bool _isChecked = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: _isChecked,
          onChanged: (value) {
            setState(() {
              _isChecked = value ?? false;
            });
            widget.onChanged(value);
          },
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              text: "I agree to the ",
              children: [
                TextSpan(
                  text: "Terms of Service",
                  style: AppTextStyles.bodyMedium().copyWith(
                      decoration: TextDecoration.underline,
                      color: AppColors.primary,
                      fontFamily: AppTextStyles.mano),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      print("Terms of Service clicked");
                    },
                ),
                TextSpan(
                  text: " and ",
                ),
                TextSpan(
                  text: "Privacy Policy",
                  style: AppTextStyles.bodyMedium().copyWith(
                      decoration: TextDecoration.underline,
                      color: AppColors.primary,
                      fontFamily: AppTextStyles.mano),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      print("Privacy Policy clicked");
                    },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
