import 'group_message_entity.dart';

class GroupEntity {
  final String id;
  final String name;
  final String description;
  final String adminId;
  final Map<String, String> membersWithRoles;
  final DateTime createdAt;
  final GroupMessageEntity? lastMessage;
  final int messageCount;
  final bool isPublic;
  final int maxMembers;
  final DateTime lastActiveAt;

  GroupEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.adminId,
    required this.membersWithRoles,
    required this.createdAt,
    this.lastMessage,
    this.messageCount = 0,
    this.isPublic = true,
    this.maxMembers = 100,
    DateTime? lastActiveAt,
  }) : lastActiveAt = lastActiveAt ?? createdAt;
}
