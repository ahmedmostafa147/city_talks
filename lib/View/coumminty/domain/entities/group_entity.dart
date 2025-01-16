import 'group_message_entity.dart';

class GroupEntity {
  final String id;
  final String name;
  final String description;
  final String adminId;
  final Map<String, String> membersWithRoles;
  final GroupMessageEntity? lastMessage;
  final bool isPublic;
  final int maxMembers;

  GroupEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.adminId,
    required this.membersWithRoles,
    this.lastMessage,
    this.isPublic = true,
    this.maxMembers = 100,
  });
}
