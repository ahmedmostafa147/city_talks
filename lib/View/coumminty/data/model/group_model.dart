import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/group_entity.dart';
import 'group_message_model.dart';

class GroupModel extends GroupEntity {
  const GroupModel({
    required super.id,
    required super.name,
    required super.description,
    required super.adminId,
    required super.membersWithRoles,
    required super.createdAt, // DateTime
    super.lastMessage,
    super.isPublic = true,
    super.maxMembers = 100,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'adminId': adminId,
      'membersWithRoles': membersWithRoles,
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': lastMessage != null
          ? GroupMessageModel.fromEntity(lastMessage!).toMap()
          : null,
      'isPublic': isPublic,
      'maxMembers': maxMembers,
    };
  }

  factory GroupModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime parseTimestamp(dynamic value) {
      if (value is Timestamp) {
        return value.toDate(); // تحويل Timestamp إلى DateTime
      } else if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.now(); // قيمة افتراضية إذا كان الحقل مفقودًا
    }

    return GroupModel(
      id: id,
      name: map['name'] ?? 'No Name', // قيمة افتراضية إذا كان الحقل مفقودًا
      description: map['description'] ?? 'No Description', // قيمة افتراضية
      adminId: map['adminId'] ?? '', // قيمة افتراضية
      membersWithRoles: Map<String, String>.from(map['membersWithRoles'] ?? {}),
      createdAt:
          parseTimestamp(map['createdAt']), // تحويل Timestamp إلى DateTime
      lastMessage: map['lastMessage'] != null
          ? GroupMessageModel.fromJson(
              map['lastMessage']) // استخدام GroupMessageModel.fromJson
          : null,
      isPublic: map['isPublic'] ?? true, // قيمة افتراضية
      maxMembers: map['maxMembers'] ?? 100, // قيمة افتراضية
    );
  }

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'No Name',
      description: json['description'] ?? 'No Description',
      adminId: json['adminId'] ?? '',
      membersWithRoles:
          Map<String, String>.from(json['membersWithRoles'] ?? {}),
      createdAt: json['createdAt'],
      lastMessage: json['lastMessage'] != null
          ? GroupMessageModel.fromJson(json['lastMessage'])
          : null,
      isPublic: json['isPublic'] ?? true,
      maxMembers: json['maxMembers'] ?? 100,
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
      lastMessage: entity.lastMessage,
      isPublic: entity.isPublic,
      maxMembers: entity.maxMembers,
    );
  }
}
