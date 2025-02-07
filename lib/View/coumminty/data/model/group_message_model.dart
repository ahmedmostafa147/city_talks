import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/group_message_entity.dart';

part 'group_message_model.g.dart';

@HiveType(typeId: 2)
class GroupMessageModel extends GroupMessageEntity {
  @HiveField(0)
  @override
  final String id;

  @HiveField(1)
  @override
  final String groupId;

  @HiveField(2)
  @override
  final String content;

  @HiveField(3)
  @override
  final String senderId;

  @HiveField(4)
  @override
  final DateTime timestamp;

  @HiveField(5)
  @override
  final MessageGroupStatus status;

  @HiveField(6)
  @override
  final String? mediaUrl;

  @HiveField(7)
  @override
  final MessageGroupType type;

  @HiveField(8)
  @override
  final List<String> readBy;

  GroupMessageModel({
    required this.id,
    required this.groupId,
    required this.content,
    required this.senderId,
    required this.timestamp,
    required this.status,
    this.mediaUrl,
    required this.type,
    required this.readBy,
  }) : super(
          id: id,
          groupId: groupId,
          content: content,
          senderId: senderId,
          timestamp: timestamp,
          status: status,
          mediaUrl: mediaUrl,
          type: type,
          readBy: readBy,
        );

  factory GroupMessageModel.fromMap(Map<String, dynamic> map) {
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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupId': groupId,
      'senderId': senderId,
      'content': content,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'status': status.toString(),
      'mediaUrl': mediaUrl,
      'type': type.toString(),
      'readBy': readBy,
    };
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

  factory GroupMessageModel.fromJson(Map<String, dynamic> json) {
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

    return GroupMessageModel(
      id: json['id'],
      groupId: json['groupId'],
      senderId: json['senderId'],
      content: json['content'],
      timestamp: parseTimestamp(json['timestamp']),
      status: MessageGroupStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => MessageGroupStatus.sent,
      ),
      mediaUrl: json['mediaUrl'],
      type: MessageGroupType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => MessageGroupType.text,
      ),
      readBy: List<String>.from(json['readBy']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'senderId': senderId,
      'content': content,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'status': status.toString(),
      'mediaUrl': mediaUrl,
      'type': type.toString(),
      'readBy': readBy,
    };
  }
}
