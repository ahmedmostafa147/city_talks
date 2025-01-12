import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';


import '../../../../../widget/failure_snack_bar.dart';
import '../../auth_widgets/custom_button_auth.dart';
import '../../auth_widgets/custom_logo_auth.dart';
import '../../auth_widgets/text_form_field.dart';
import '../../login/widgets/regeister_prompt.dart';
import '../cubit/register_cubit.dart';
import 'image_picker.dart';
import 'terms_and_conditions_widget.dart';

class RegisterViewBody extends StatefulWidget {
  RegisterViewBody({super.key});

  @override
  State<RegisterViewBody> createState() => _RegisterViewBodyState();
}

class _RegisterViewBodyState extends State<RegisterViewBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;
  late String email, password, name;
  File? _selectedImage;
  bool _isTermsAccepted = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Form(
        key: _formKey,
        autovalidateMode: autovalidateMode,
        child: ListView(
          children: [
            AuthHeader(
              title: "REGISTER",
              greetingMessage: "Welcome To CITY TALKS",
            ),
            SizedBox(height: 20.h),
            Column(children: [
              ImagePickerWidget(
                onImageSelected: (image) {
                  setState(() {
                    _selectedImage = image;
                  });
                },
              ),
              SizedBox(height: 20.h),
              CustomTextFormField(
                onSaved: (value) {
                  name = value!;
                },
                isPassword: false,
                hintText: "Enter Your Name",
                labelText: "Name",
                keyboardType: TextInputType.text,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter your name";
                  }
                  return null;
                },
              ),
              SizedBox(height: 20.h),
              CustomTextFormField(
                onSaved: (value) {
                  email = value!;
                },
                isPassword: false,
                hintText: "Enter Your Email",
                labelText: "Email",
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Email is required";
                  } else if (!RegExp(
                          r"^[a-zA-Z0-9.+_-]+@[a-zA-Z0-9._-]+\.[a-zA-Z]+$")
                      .hasMatch(value)) {
                    return "Enter a valid email address";
                  }
                  return null;
                },
              ),
              SizedBox(height: 20.h),
              CustomTextFormField(
                onSaved: (value) {
                  password = value!;
                },
                keyboardType: TextInputType.visiblePassword,
                hintText: "Enter Your Password",
                labelText: "Password",
                isPassword: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter your password";
                  }
                  return null;
                },
              ),
              SizedBox(height: 20.h),
              // ويدجت الشروط والأحكام
              TermsAndConditionsWidget(
                onChanged: (value) {
                  setState(() {
                    _isTermsAccepted = value ?? false;
                  });
                },
              ),
              SizedBox(height: 20.h),
              CustomButtonAuth(
                title: "Register",
                onPressed: () {
                  if (_formKey.currentState!.validate() && _isTermsAccepted) {
                    _formKey.currentState!.save();
                    context.read<RegisterCubit>().registerWithEmailAndPassword(
                        email, password, name, _selectedImage);
                    print("Register");
                  } else if (!_isTermsAccepted) {
                    ScaffoldMessenger.of(context).showSnackBar(FailureSnackBar(
                        context: context,
                        title: "Terms and Conditions",
                        message: "Please accept the terms and conditions"));
                  } else {
                    setState(() {
                      autovalidateMode = AutovalidateMode.always;
                    });
                  }
                },
              ),
              RegisterPrompt(
                onPressed: () {
                  context.push('/login');
                },
                textAnAccount: "Already have an account?",
                textloginOrRegister: "Login",
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
