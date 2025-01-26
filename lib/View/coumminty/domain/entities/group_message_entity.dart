import 'package:equatable/equatable.dart';

enum MessageGroupType { text, image, video, voice, file }

enum MessageGroupStatus { sending, sent, delivered, read, failed }

class GroupMessageEntity extends Equatable {
  final String id;
  final String groupId;
  final String senderId;
  final String content;
  final DateTime timestamp;
  final MessageGroupStatus status;
  final String? mediaUrl;
  final MessageGroupType type;
  final List<String> readBy;

  const GroupMessageEntity({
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

  @override
  List<Object?> get props => [
        id,
        groupId,
        senderId,
        content,
        timestamp,
        status,
        mediaUrl,
        type,
        readBy
      ];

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
}
