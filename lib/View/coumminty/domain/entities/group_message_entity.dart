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
}
