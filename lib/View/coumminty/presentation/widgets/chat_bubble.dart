import 'package:audioplayers/audioplayers.dart';
import 'package:city_talks/core/utils/functions.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/message_entity.dart';
import 'message_status_helper.dart';

class ChatBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;

  const ChatBubble({
    Key? key,
    required this.message,
    required this.isMe,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DismissibleBubble(
      key: ValueKey(message.id),
      isMe: isMe,
      child: GestureDetector(
        onTap: () {},
        onLongPress: () {},
        child: ChatBubbleContainer(
          message: message,
          isMe: isMe,
        ),
      ),
    );
  }
}

class DismissibleBubble extends StatelessWidget {
  final Widget child;
  final bool isMe;

  const DismissibleBubble({
    required Key key,
    required this.child,
    required this.isMe,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: key!,
      direction:
          isMe ? DismissDirection.endToStart : DismissDirection.startToEnd,
      onDismissed: (direction) {
        // Handle dismiss action (e.g., delete message)
      },
      background: Container(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        color: Colors.red,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: child,
      ),
    );
  }
}

class ChatBubbleContainer extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;

  const ChatBubbleContainer({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final bubbleColor = isMe
        ? (isDarkMode
            ? AppColors.chatBubbleSentDark
            : AppColors.chatBubbleSentLight)
        : (isDarkMode
            ? AppColors.chatBubbleReceivedDark
            : AppColors.chatBubbleReceivedLight);

    final textColor = isMe
        ? AppColors.white
        : (isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDarkMode ? Colors.black26 : Colors.grey.shade300,
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          MessageContent(message: message, textColor: textColor),
          const SizedBox(height: 4),
          MessageFooter(message: message, isMe: isMe),
        ],
      ),
    );
  }
}

class MessageContent extends StatelessWidget {
  final MessageEntity message;
  final Color textColor;

  const MessageContent({
    super.key,
    required this.message,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    switch (message.type) {
      case MessageType.text:
        return Text(
          message.content,
          style: AppTextStyles.bodyLarge().copyWith(
            color: textColor,
            fontWeight: FontWeight.w800,
          ),
          maxLines: null,
          overflow: TextOverflow.visible,
        );
      case MessageType.image:
        return Image.network(
          message.mediaUrl ?? '',
          width: 200,
          height: 200,
          fit: BoxFit.cover,
        );
      case MessageType.voice:
        return AudioPlayerWidget(audioUrl: message.mediaUrl ?? '');
      default:
        return const SizedBox.shrink();
    }
  }
}

class MessageFooter extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;

  const MessageFooter({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final iconColor =
        isDarkMode ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          formatMessageTime(message.timestamp),
          style: TextStyle(
            fontSize: 10,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 4),
        MessageStatusIcon(status: message.status, iconColor: iconColor),
      ],
    );
  }
}

class AudioPlayerWidget extends StatefulWidget {
  final String audioUrl;

  const AudioPlayerWidget({super.key, required this.audioUrl});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
          onPressed: _togglePlay,
        ),
        const Text('Voice message'),
      ],
    );
  }

  void _togglePlay() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play(UrlSource(widget.audioUrl));
    }
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }
}
