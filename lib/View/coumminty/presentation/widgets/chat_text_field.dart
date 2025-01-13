import 'dart:developer';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ChatInputWidget extends StatefulWidget {
  final Function(String) onSendMessage;
  final Function() onStartRecording;
  final Function() onStopRecording;

  const ChatInputWidget({
    super.key,
    required this.onSendMessage,
    required this.onStartRecording,
    required this.onStopRecording,
  });

  @override
  _ChatInputWidgetState createState() => _ChatInputWidgetState();
}

class _ChatInputWidgetState extends State<ChatInputWidget> {
  final TextEditingController _messageController = TextEditingController();
  bool _isRecording = false;
  bool _isEmojiVisible = false;
  final FocusNode _focusNode = FocusNode();
  bool _isSending = false;

  void _sendMessage() async {
    if (_isSending) return;

    final messageContent = _messageController.text.trim();
    if (messageContent.isNotEmpty) {
      setState(() {
        _isSending = true;
      });

      widget.onSendMessage(messageContent);
      _messageController.clear();

      await Future.delayed(Duration(milliseconds: 500)); // debounce

      setState(() {
        _isSending = false;
      });
    }
  }

  void _toggleRecording() {
    setState(() {
      _isRecording = !_isRecording;
    });
    if (_isRecording) {
      widget.onStartRecording();
    } else {
      widget.onStopRecording();
    }
  }

  void _attachFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      PlatformFile file = result.files.first;
      log("File path: ${file.path}");
    }
  }

  void _openCamera() async {
    if (await Permission.camera.request().isGranted) {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        log("Image path: ${pickedFile.path}");
      }
    } else {
      log("Camera permission denied");
    }
  }

  void _toggleEmojiKeyboard() {
    setState(() {
      _isEmojiVisible = !_isEmojiVisible;
      if (_isEmojiVisible) {
        _focusNode.unfocus();
      } else {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _messageController.addListener(() {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.emoji_emotions_outlined),
                onPressed: _toggleEmojiKeyboard,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
              ),
              Expanded(
                child: TextField(
                  controller: _messageController,
                  focusNode: _focusNode,
                  decoration: InputDecoration(
                    hintText: 'Type a message',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              IconButton(
                onPressed: _attachFile,
                icon: Icon(Icons.attach_file),
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
              ),
              IconButton(
                onPressed: _openCamera,
                icon: Icon(Icons.camera_alt),
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
              ),
              _messageController.text.isEmpty
                  ? Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.green,
                      ),
                      child: IconButton(
                        icon: Icon(
                          _isRecording ? Icons.stop : Icons.mic,
                          color: Colors.white,
                        ),
                        onPressed: _toggleRecording,
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Icons.send, color: Colors.green),
                      onPressed: _sendMessage,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
            ],
          ),
        ),
        if (_isEmojiVisible)
          SizedBox(
            height: 250.h,
            child: EmojiPicker(
              onEmojiSelected: (category, emoji) {
                _messageController.text += emoji.emoji;
              },
            ),
          ),
      ],
    );
  }
}
