import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/group_entity.dart';
import 'group_message_model.dart';

part 'group_model.g.dart';

@HiveType(typeId: 3)
class GroupModel extends GroupEntity {
  @HiveField(0)
  @override
  final String id;

  @HiveField(1)
  @override
  final String name;

  @HiveField(2)
  @override
  final String description;

  @HiveField(3)
  @override
  final String adminId;

  @HiveField(4)
  @override
  final Map<String, String> membersWithRoles;

  @HiveField(5)
  @override
  final DateTime createdAt;

  @HiveField(6)
  @override
  final GroupMessageModel? lastMessage;

  @HiveField(7)
  @override
  final bool isPublic;

  @HiveField(8)
  @override
  final int maxMembers;

  GroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.adminId,
    required this.membersWithRoles,
    required this.createdAt,
    this.lastMessage,
    this.isPublic = true,
    this.maxMembers = 100,
  }) : super(
          id: id,
          name: name,
          description: description,
          adminId: adminId,
          membersWithRoles: membersWithRoles,
          createdAt: createdAt,
          lastMessage: lastMessage,
          isPublic: isPublic,
          maxMembers: maxMembers,
        );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'adminId': adminId,
      'membersWithRoles': membersWithRoles,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastMessage': lastMessage?.toMap(),
      'isPublic': isPublic,
      'maxMembers': maxMembers,
    };
  }

  factory GroupModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseTimestamp(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      } else if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      } else if (value is String) {
        // إضافة حالة للتعامل مع النصوص إذا لزم الأمر
        return DateTime.parse(value);
      }
      throw FormatException('Invalid timestamp format');
    }

    return GroupModel(
      id: id,
      name: map['name'] ?? 'No Name',
      description: map['description'] ?? 'No Description',
      adminId: map['adminId'] ?? '',
      membersWithRoles: Map<String, String>.from(map['membersWithRoles'] ?? {}),
      createdAt: parseTimestamp(map['createdAt']),
      lastMessage: map['lastMessage'] != null
          ? GroupMessageModel.fromMap(map['lastMessage'])
          : null,
      isPublic: map['isPublic'] ?? true,
      maxMembers: map['maxMembers'] ?? 100,
    );
  }

  factory GroupModel.fromEntity(GroupEntity entity) {
    return GroupModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      adminId: entity.adminId,
      membersWithRoles: entity.membersWithRoles,
      createdAt: entity.createdAt,
      lastMessage: entity.lastMessage != null
          ? GroupMessageModel.fromEntity(entity.lastMessage!)
          : null,
      isPublic: entity.isPublic,
      maxMembers: entity.maxMembers,
    );
  }
}
