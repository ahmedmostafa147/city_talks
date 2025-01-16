import '../../domain/entities/group_message_entity.dart';

class GroupMessageModel extends GroupMessageEntity {
  GroupMessageModel({
    required super.id,
    required super.groupId,
    required super.senderId,
    required super.content,
    required super.timestamp,
    required super.status,
    super.mediaUrl,
    super.type,
    super.readBy,
  });

  // تحويل إلى Map
  @override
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

  // إنشاء من Map
  factory GroupMessageModel.fromMap(Map<String, dynamic> map) {
    return GroupMessageModel(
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
  // Convert to entity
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

  // Create from entity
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
  factory GroupMessageModel.fromJson(Map<String, dynamic> json) {
    return GroupMessageModel(
      id: json['id'],
      groupId: json['groupId'],
      senderId: json['senderId'],
      content: json['content'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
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
}
