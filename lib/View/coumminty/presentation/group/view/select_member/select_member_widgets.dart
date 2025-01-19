import 'package:city_talks/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import '../../../../../../Core/theme/app_colors.dart';
import '../../../../../auth/data/model/auth_user_model.dart';

class UserTile extends StatelessWidget {
  final AuthUserModel user;
  final bool isSelected;
  final Function(bool) onSelected;

  const UserTile({
    super.key,
    required this.user,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      color: isSelected ? theme.primaryColor : theme.colorScheme.surface,
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(user.imageUrl ?? ""),
          radius: 25,
          child: user.imageUrl == null ? const Icon(Icons.person) : null,
        ),
        title: Text(user.name, style: AppTextStyles.bodyLarge()),
        subtitle: Text(user.email, style: AppTextStyles.bodySmall()),
        trailing: Checkbox(
          value: isSelected,
          onChanged: (value) => onSelected(value ?? false),
          activeColor: theme.primaryColor,
        ),
        onTap: () => onSelected(!isSelected),
      ),
    );
  }
}

class CreateGroupButton extends StatelessWidget {
  final VoidCallback onPressed;

  const CreateGroupButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: theme.primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: onPressed,
          child: Text("Create Group", style: AppTextStyles.h1()),
        ),
      ),
    );
  }
}
