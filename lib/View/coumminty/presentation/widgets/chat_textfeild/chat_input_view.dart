import 'package:flutter/material.dart';
import 'package:record/record.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../domain/entities/message_entity.dart';
import 'voive_recorder.dart';

class ChatInputView extends StatefulWidget {
  final Function(String, MessageType, {String? mediaUrl, int? size})
      onSendMessage;

  const ChatInputView({
    super.key,
    required this.onSendMessage,
  });

  @override
  State<ChatInputView> createState() => _ChatInputViewState();
}

class _ChatInputViewState extends State<ChatInputView> {
  final TextEditingController _textController = TextEditingController();
  final AudioRecorder _audioRecorder = AudioRecorder();

  bool _isVoiceMode = false;

  void _sendTextMessage() {
    final messageText = _textController.text.trim();
    if (messageText.isNotEmpty) {
      widget.onSendMessage(messageText, MessageType.text);
      _textController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(AppDimensions.paddingM),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              _isVoiceMode ? Icons.keyboard : Icons.mic,
              color: AppColors.primary,
            ),
            onPressed: () {
              setState(() {
                _isVoiceMode = !_isVoiceMode;
              });
            },
          ),

          Expanded(
            child: _isVoiceMode
                ? VoiceRecordingWidget(
                    onRecordComplete: (path, duration) {
                      widget.onSendMessage('Voice message', MessageType.voice,
                          mediaUrl: path, size: duration.inMilliseconds);
                    },
                  )
                : _buildTextField(),
          ),

          // Send/Action button
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _textController,
            builder: (context, value, child) {
              return IconButton(
                icon: Icon(
                  _isVoiceMode
                      ? Icons.send
                      : (value.text.isEmpty ? Icons.add : Icons.send),
                  color: AppColors.primary,
                ),
                onPressed: _isVoiceMode
                    ? null
                    : (value.text.isEmpty ? _pickFile : _sendTextMessage),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField() {
    return TextField(
      controller: _textController,
      decoration: InputDecoration(
        hintText: "Type a message...",
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      maxLines: null,
    );
  }

  void _pickFile() {
    // Implement file picking logic
  }

  @override
  void dispose() {
    _textController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }
}
