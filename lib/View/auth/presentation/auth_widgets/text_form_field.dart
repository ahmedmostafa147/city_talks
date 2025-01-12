import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_text_styles.dart';

class CustomTextFormField extends StatefulWidget {
  final String hintText;
  final String? labelText;
  final String? Function(String?)? validator;
  final bool isPassword;
  final TextInputType? keyboardType;
  final void Function(String?)? onSaved;
  final void Function(String)? onChanged;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final TextEditingController? controller;
  final String? initialValue;
  final int? maxLines;
  final int? minLines;
  final InputBorder? border;
  final Color? fillColor;

  CustomTextFormField({
    Key? key,
    required this.hintText,
    this.labelText,
    this.validator,
    required this.isPassword,
    this.keyboardType,
    this.onSaved,
    this.onChanged,
    this.suffixIcon,
    this.prefixIcon,
    this.controller,
    this.initialValue,
    this.maxLines,
    this.minLines,
    this.border,
    this.fillColor,
  })  : assert(!isPassword || maxLines == null || maxLines == 1,
            'Obscured fields cannot be multiline.'),
        super(key: key);

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      style: AppTextStyles.bodyLarge().copyWith(
        fontSize: 18.sp,
        fontWeight: FontWeight.w300,
      ),
      controller: widget.controller,
      onSaved: widget.onSaved,
      onChanged: widget.onChanged,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      textInputAction: TextInputAction.next,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      obscureText: widget.isPassword ? _obscureText : false,
      initialValue: widget.initialValue,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      minLines: widget.minLines,
      decoration: InputDecoration(
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
              )
            : widget.suffixIcon,
        hintText: widget.hintText,
        labelText: widget.labelText,
      ),
    );
  }
}
