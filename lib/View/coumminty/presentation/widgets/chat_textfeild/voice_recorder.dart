import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class VoiceRecordingWidget extends StatefulWidget {
  final Function(String path, Duration duration) onRecordComplete;

  const VoiceRecordingWidget({Key? key, required this.onRecordComplete})
      : super(key: key);

  @override
  _VoiceRecordingWidgetState createState() => _VoiceRecordingWidgetState();
}

class _VoiceRecordingWidgetState extends State<VoiceRecordingWidget> {
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  bool _isCancelled = false;
  String? _audioPath;
  Duration _recordDuration = Duration.zero;
  Timer? _timer;
  double _slideOffset = 0;

  void _startRecording() async {
    if (await _audioRecorder.hasPermission()) {
      final directory = Platform.isIOS
          ? await getTemporaryDirectory()
          : await getExternalStorageDirectory();

      final filePath =
          '${directory!.path}/${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _audioRecorder.start(
        RecordConfig(encoder: AudioEncoder.aacLc),
        path: filePath,
      );

      setState(() {
        _isRecording = true;
        _isCancelled = false;
        _audioPath = filePath;
      });

      _startTimer();
    }
  }

  void _stopRecording() async {
    if (_isCancelled) return;

    final path = await _audioRecorder.stop();
    _timer?.cancel();

    if (path != null && _recordDuration > const Duration(seconds: 1)) {
      widget.onRecordComplete(path, _recordDuration);
    }

    setState(() {
      _isRecording = false;
      _recordDuration = Duration.zero;
      _slideOffset = 0;
    });
  }

  void _cancelRecording() async {
    await _audioRecorder.stop();
    _timer?.cancel();

    setState(() {
      _isRecording = false;
      _isCancelled = true;
      _recordDuration = Duration.zero;
      _slideOffset = 0;
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _recordDuration += const Duration(seconds: 1);
      });
    });
  }

  String _formatDuration(Duration duration) {
    return '${duration.inMinutes.toString().padLeft(2, '0')}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => _startRecording(),
      onLongPressMoveUpdate: (details) {
        setState(() {
          _slideOffset = details.offsetFromOrigin.dx;
        });
      },
      onLongPressEnd: (_) {
        if (_slideOffset < -100) {
          _cancelRecording();
        } else {
          _stopRecording();
        }
      },
      child: _buildRecordingUI(),
    );
  }

  Widget _buildRecordingUI() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: _isRecording ? Colors.red[100] : Colors.transparent,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.mic,
              color: _isRecording ? Colors.red : Colors.blue,
            ),
            const SizedBox(width: 8),
            if (_isRecording) ...[
              Text(_formatDuration(_recordDuration)),
              const SizedBox(width: 8),
              Text(
                _slideOffset < -100 ? 'Release to cancel' : 'Slide to cancel',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }
}
