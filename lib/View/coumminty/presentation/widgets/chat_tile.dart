import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/functions.dart';
import '../../../auth/domain/entites/auth_user_entites.dart';
import '../../domain/entities/chat_entity.dart';

class ChatTile extends StatelessWidget {
  const ChatTile({
    super.key,
    this.onTap,
    required this.user,
    this.chatEntity,
  });

  final AuthUserEntites user;
  final ChatEntity? chatEntity;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundImage:
            user.imageUrl != null ? NetworkImage(user.imageUrl!) : null,
        child: user.imageUrl == null ? Text(user.name[0]) : null,
      ),
      title: Text(user.name),
      contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      subtitle: Text(
        chatEntity?.lastMessage != null
            ? chatEntity!.lastMessage!.content
            : 'No messages yet.',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            chatEntity?.lastMessage != null
                ? formatMessageTime(chatEntity!.lastMessage!.timestamp)
                : '',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
