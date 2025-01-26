import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/group_message_entity.dart';

class GroupMessageModel extends GroupMessageEntity {
  GroupMessageModel({
    required super.id,
    required super.groupId,
    required super.content,
    required super.senderId,
    required super.timestamp,
    required super.status,
    super.mediaUrl,
    super.type,
    super.readBy,
  });

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupId': groupId,
      'senderId': senderId,
      'content': content,
      'timestamp': FieldValue.serverTimestamp(),
      'status': status.toString(),
      'mediaUrl': mediaUrl,
      'type': type.toString(),
      'readBy': readBy,
    };
  }

  Map<String, dynamic> toJson() {
    return toMap(); // استخدام toMap مباشرةً لتجنب التكرار
  }

  factory GroupMessageModel.fromMap(Map<String, dynamic> map) {
    DateTime parseTimestamp(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      } else if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.now();
    }

    return GroupMessageModel(
      id: map['id'] ?? '',
      groupId: map['groupId'] ?? '',
      senderId: map['senderId'] ?? '',
      content: map['content'] ?? '',
      timestamp: parseTimestamp(map['timestamp']),
      status: MessageGroupStatus.values.firstWhere(
        (e) => e.toString() == map['status'],
        orElse: () => MessageGroupStatus.sent,
      ),
      mediaUrl: map['mediaUrl'],
      type: MessageGroupType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => MessageGroupType.text,
      ),
      readBy: List<String>.from(map['readBy'] ?? []),
    );
  }

  factory GroupMessageModel.fromJson(Map<String, dynamic> json) {
    return GroupMessageModel.fromMap(json); // استخدام fromMap مباشرةً
  }

  GroupMessageEntity toEntity() {
    return GroupMessageEntity(
      id: id,
      groupId: groupId,
      senderId: senderId,
      content: content,
      timestamp: timestamp,
      status: status,
      mediaUrl: mediaUrl,
      type: type,
      readBy: readBy,
    );
  }

  factory GroupMessageModel.fromEntity(GroupMessageEntity entity) {
    return GroupMessageModel(
      id: entity.id,
      groupId: entity.groupId,
      senderId: entity.senderId,
      content: entity.content,
      timestamp: entity.timestamp,
      status: entity.status,
      mediaUrl: entity.mediaUrl,
      type: entity.type,
      readBy: entity.readBy,
    );
  }
}
