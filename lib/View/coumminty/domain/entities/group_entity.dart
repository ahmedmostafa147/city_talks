import 'package:equatable/equatable.dart';
import 'group_message_entity.dart';

class GroupEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String adminId;
  final DateTime createdAt; // DateTime وليس Timestamp
  final String? imageUrl;
  final Map<String, String> membersWithRoles;
  final GroupMessageEntity? lastMessage;
  final bool isPublic;
  final int maxMembers;

  const GroupEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.adminId,
    required this.createdAt, // DateTime
    required this.membersWithRoles,
    this.imageUrl,
    this.lastMessage,
    this.isPublic = true,
    this.maxMembers = 100,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        adminId,
        createdAt,
        membersWithRoles,
        imageUrl,
        lastMessage,
        isPublic,
        maxMembers
      ];
}
