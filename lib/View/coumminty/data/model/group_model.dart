import '../../domain/entities/group_entity.dart';
import '../../domain/entities/group_message_entity.dart';

class GroupModel {
  final String id;
  final String name;
  final String description;
  final String adminId;
  final Map<String, String> membersWithRoles;
  final GroupMessageEntity? lastMessage;
  final bool isPublic;
  final int maxMembers;

  GroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.adminId,
    required this.membersWithRoles,
    this.lastMessage,
    this.isPublic = true,
    this.maxMembers = 100,
  });

  // تحويل GroupModel إلى GroupEntity
  GroupEntity toEntity() {
    return GroupEntity(
      id: id,
      name: name,
      description: description,
      adminId: adminId,
      membersWithRoles: membersWithRoles,
      lastMessage: lastMessage,
      isPublic: isPublic,
      maxMembers: maxMembers,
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
      lastMessage: entity.lastMessage,
      isPublic: entity.isPublic,
      maxMembers: entity.maxMembers,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id, // أضف هذا الحقل
      'name': name,
      'description': description,
      'adminId': adminId,
      'membersWithRoles': membersWithRoles,
      'lastMessage': lastMessage?.toMap(),
      'isPublic': isPublic,
      'maxMembers': maxMembers,
    };
  }

  // تحويل Map إلى GroupModel

  factory GroupModel.fromMap(Map<String, dynamic> map, String id) {
    return GroupModel(
      id: id,
      name: map['name'],
      description: map['description'],
      adminId: map['adminId'],
      membersWithRoles: map['membersWithRoles'],
      lastMessage: map['lastMessage'],
      isPublic: map['isPublic'],
      maxMembers: map['maxMembers'],
    );
  }

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'] ?? '', // قيمة افتراضية إذا كان الحقل مفقوداً
      name: json['name'] ?? 'No Name', // قيمة افتراضية إذا كان الحقل مفقوداً
      description: json['description'] ??
          'No Description', // قيمة افتراضية إذا كان الحقل مفقوداً
      adminId: json['adminId'] ?? '', // قيمة افتراضية إذا كان الحقل مفقوداً
      membersWithRoles: Map<String, String>.from(json['membersWithRoles'] ??
          {}), // قيمة افتراضية إذا كان الحقل مفقوداً
      // تحويل Timestamp إلى DateTime
      lastMessage: json['lastMessage'] != null
          ? GroupMessageEntity.fromJson(json['lastMessage'])
          : null, // lastMessage يمكن أن تكون null

      isPublic: json['isPublic'] ?? true,
      maxMembers: json['maxMembers'] ?? 100,
    );
  }
}
