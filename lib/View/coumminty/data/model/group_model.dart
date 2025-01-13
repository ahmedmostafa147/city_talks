import '../../domain/entities/group_entity.dart';
import '../../domain/entities/group_message_entity.dart';

class GroupModel {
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

  GroupModel({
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

  // تحويل GroupModel إلى GroupEntity
  GroupEntity toEntity() {
    return GroupEntity(
      id: id,
      name: name,
      description: description,
      adminId: adminId,
      membersWithRoles: membersWithRoles,
      createdAt: createdAt,
      lastMessage: lastMessage,
      messageCount: messageCount,
      isPublic: isPublic,
      maxMembers: maxMembers,
      lastActiveAt: lastActiveAt,
    );
  }

  // تحويل GroupEntity إلى GroupModel
  factory GroupModel.fromEntity(GroupEntity entity) {
    return GroupModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      adminId: entity.adminId,
      membersWithRoles: entity.membersWithRoles,
      createdAt: entity.createdAt,
      lastMessage: entity.lastMessage,
      messageCount: entity.messageCount,
      isPublic: entity.isPublic,
      maxMembers: entity.maxMembers,
      lastActiveAt: entity.lastActiveAt,
    );
  }

  // تحويل GroupModel إلى Map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'adminId': adminId,
      'membersWithRoles': membersWithRoles,
      'createdAt': createdAt,
      'lastMessage': lastMessage,
      'messageCount': messageCount,
      'isPublic': isPublic,
      'maxMembers': maxMembers,
      'lastActiveAt': lastActiveAt,
    };
  }
}
