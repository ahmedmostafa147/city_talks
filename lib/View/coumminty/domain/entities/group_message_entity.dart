import 'package:flutter/foundation.dart';

enum MessageGroupType { text, image, video, file, audio }

enum MessageGroupStatus { sent, delivered, read }

class GroupMessageEntity {
  final String id;
  final String groupId;
  final String senderId;
  final String content;
  final DateTime timestamp;
  final MessageGroupStatus status;
  final String? mediaUrl;
  final MessageGroupType type;
  final List<String> readBy;
  GroupMessageEntity({
    required this.id,
    required this.groupId,
    required this.senderId,
    required this.content,
    required this.timestamp,
    required this.status,
    this.mediaUrl,
    this.type = MessageGroupType.text,
    this.readBy = const [],
  });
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

  factory GroupMessageEntity.fromMap(Map<String, dynamic> map) {
    return GroupMessageEntity(
      id: map['id'],
      groupId: map['groupId'],
      senderId: map['senderId'],
      content: map['content'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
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
  factory GroupMessageEntity.fromJson(Map<String, dynamic> json) {
    return GroupMessageEntity(
      id: json['id'] ?? '',
      groupId: json['groupId'] ?? '',
      senderId: json['senderId'] ?? '',
      content: json['content'] ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(
          json['timestamp'] ?? 0), // default value if the field is missing
      status: MessageGroupStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => MessageGroupStatus.sent,
      ),
      mediaUrl: json['mediaUrl'],
      type: MessageGroupType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => MessageGroupType.text,
      ),
      readBy: List<String>.from(json['readBy'] ?? []),
    );
  }

  GroupMessageEntity copyWith({
    String? id,
    String? groupId,
    String? senderId,
    String? content,
    DateTime? timestamp,
    MessageGroupStatus? status,
    String? mediaUrl,
    MessageGroupType? type,
    List<String>? readBy,
  }) {
    return GroupMessageEntity(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      type: type ?? this.type,
      readBy: readBy ?? this.readBy,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is GroupMessageEntity &&
        other.id == id &&
        other.groupId == groupId &&
        other.senderId == senderId &&
        other.content == content &&
        other.timestamp == timestamp &&
        other.status == status &&
        other.mediaUrl == mediaUrl &&
        other.type == type &&
        listEquals(other.readBy, readBy);
  }

  @override
  int get hashCode {
    return id.hashCode ^
        groupId.hashCode ^
        senderId.hashCode ^
        content.hashCode ^
        timestamp.hashCode ^
        status.hashCode ^
        mediaUrl.hashCode ^
        type.hashCode ^
        readBy.hashCode;
  }
}
