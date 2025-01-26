import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../Core/theme/app_text_styles.dart';
import '../../../../../widget/custom_material_button.dart';
import '../../../../auth/presentation/widgets/custom__auth_material_button.dart';
import '../group_cubit/group_cubit.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../injection_container.dart';
import '../../../domain/repo/group_repo.dart';
import 'group_image.dart';
import 'group_textfield.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  void _onImageSelected() {}

  void _onNextPressed() {
    if (_formKey.currentState!.validate()) {
      context.push(
        '/selectMembersScreen',
        extra: {
          'name': _nameController.text,
          'description': _descriptionController.text,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GroupCubit(
        sl<IGroupRepository>(),
        sl<FirebaseAuthService>(),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Create Group'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GroupImageWidget(onImageSelected: _onImageSelected),
                  SizedBox(height: 32.h),
                  Column(
                    children: [
                      GroupCustomTextFormField(
                        controller: _nameController,
                        labelText: "Group Name",
                        hintText: "Enter Group Name",
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter a group name";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      GroupCustomTextFormField(
                        controller: _descriptionController,
                        labelText: "Group Description",
                        hintText: "Enter Group Description",
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter a group description";
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 32.h),
                      CustomMaterialButton(
                        icon: Icon(
                          Icons.arrow_forward,
                        ),
                        onPressed: _onNextPressed,
                        text: 'Next',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
