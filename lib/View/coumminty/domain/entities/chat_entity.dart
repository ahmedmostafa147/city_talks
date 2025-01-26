import 'package:city_talks/View/coumminty/domain/entities/message_entity.dart';
import 'package:equatable/equatable.dart';

class ChatEntity extends Equatable {
  final String chatId;
  final List<String> participants;
  final DateTime createdAt;
  final MessageEntity? lastMessage;
  final DateTime? updatedAt;

  const ChatEntity({
    required this.chatId,
    required this.participants,
    required this.createdAt,
    this.lastMessage,
    this.updatedAt,
  });

  ChatEntity copyWith({
    String? chatId,
    List<String>? participants,
    DateTime? createdAt,
    MessageEntity? lastMessage,
    int? unreadCount,
  }) =>
      ChatEntity(
        chatId: chatId ?? this.chatId,
        participants: participants ?? this.participants,
        createdAt: createdAt ?? this.createdAt,
        lastMessage: lastMessage ?? this.lastMessage,
      );

  @override
  List<Object?> get props =>
      [chatId, participants, createdAt, lastMessage, updatedAt];
}
