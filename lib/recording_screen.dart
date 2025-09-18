import 'dart:async';
import 'package:flutter/material.dart';
import 'package:meeting_assistant/home_screen.dart';
import 'package:meeting_assistant/services/meeting_service.dart';
import 'package:meeting_assistant/utils/app_colors.dart';
import 'package:meeting_assistant/utils/text_style.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class RecordingScreen extends StatefulWidget {
  final String meetingTitle;
  final String location;
  final String time;

  const RecordingScreen({
    super.key,
    required this.meetingTitle,
    required this.location,
    required this.time,
  });

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> {
  final AudioRecorder _audioRecorder = AudioRecorder();
  final MeetingService _meetingService = MeetingService();

  bool isRecording = false;
  String? recordedFilePath;
  Timer? timer;
  int seconds = 0;

  bool isUploading = false;
  double uploadProgress = 0;

  @override
  void dispose() {
    timer?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }

  void startTimer() {
    seconds = 0;
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => seconds++);
    });
  }

  void stopTimer() {
    timer?.cancel();
  }

  String get formattedTime {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  Future<void> startStopRecording() async {
    if (isRecording) {
      final path = await _audioRecorder.stop();
      stopTimer();
      setState(() {
        isRecording = false;
        recordedFilePath = path;
      });
      if (recordedFilePath != null) {
        await uploadAndCreateMeeting(recordedFilePath!);
      }
    } else {
      if (await _audioRecorder.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        final filePath = p.join(
          dir.path,
          'audio_${DateTime.now().millisecondsSinceEpoch}.wav',
        );

        await _audioRecorder.start(
          RecordConfig(
            encoder: AudioEncoder.wav,
            numChannels: 1,
            bitRate: 128000,
            sampleRate: 16000,
          ),
          path: filePath,
        );

        startTimer();
        setState(() => isRecording = true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Microphone permission denied")),
        );
      }
    }
  }

  Future<void> uploadAndCreateMeeting(String filePath) async {
    setState(() {
      isUploading = true;
      uploadProgress = 0;
    });

    final audioUrl = await _meetingService.uploadAudioFile(filePath);

    if (audioUrl != null) {
      final success = await _meetingService.createMeeting(
        title: widget.meetingTitle,
        location: widget.location,
        meetingDuration: seconds,
        meetingDate: DateTime.now().millisecondsSinceEpoch,
        audioUrl: audioUrl,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Meeting created successfully!'
                : 'Meeting creation failed',
          ),
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(shouldFetchMeetings: true),
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Audio upload failed')));
    }

    setState(() {
      isUploading = false;
      uploadProgress = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Record Meeting Audio"),
        backgroundColor: AppColors.darkBlue,
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Meeting Info Card
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 5,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 16,
                  ),
                  child: Column(
                    children: [
                      Text(
                        widget.meetingTitle,
                        style: AppTextStyles.semiBoldHeadline,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Location: ${widget.location}",
                        style: AppTextStyles.normalHeadline,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Time: ${widget.time}",
                        style: AppTextStyles.normalHeadline,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Timer Display
              if (isRecording)
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 24,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    formattedTime,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
              const SizedBox(height: 40),

              // Record Button
              GestureDetector(
                onTap: startStopRecording,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isRecording
                          ? [Colors.red.shade400, Colors.red.shade800]
                          : [
                              Colors.deepPurple.shade400,
                              Colors.deepPurple.shade800,
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      isRecording ? Icons.stop : Icons.mic,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Upload Progress
              if (isUploading)
                if (isUploading)
                  Column(
                    children: [
                      const LinearProgressIndicator(), // Animated loading bar
                      const SizedBox(height: 8),
                      Text("Uploading...", style: AppTextStyles.mediumText),
                    ],
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
