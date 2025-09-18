import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:meeting_assistant/provider/personal_assistant_provider.dart';
import 'package:meeting_assistant/utils/date_time_utils.dart';
import 'package:provider/provider.dart';
import 'package:meeting_assistant/utils/app_colors.dart';
import 'package:meeting_assistant/utils/text_style.dart';
import 'package:just_audio/just_audio.dart';

class MeetingRecordingScreen extends StatefulWidget {
  final String meetingId;

  const MeetingRecordingScreen({super.key, required this.meetingId});

  @override
  State<StatefulWidget> createState() => _MeetingRecordingScreenState();
}

class _MeetingRecordingScreenState extends State<MeetingRecordingScreen> {
  bool isPlaying = false;
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();

    // Initialize audio player
    _audioPlayer = AudioPlayer();

    // Fetch meeting details
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MeetingProvider>(
        context,
        listen: false,
      ).fetchMeetingDetails(widget.meetingId);
    });

    // Listen to player state to update UI
    _audioPlayer.playerStateStream.listen((state) {
      setState(() {
        isPlaying = state.playing;
      });
    });
  }

  void togglePlayPause(String? url) async {
    if (url == null || url.isEmpty) return;

    if (isPlaying) {
      _audioPlayer.pause();
    } else {
      try {
        // If not already playing this URL, set it
        if (_audioPlayer.audioSource == null ||
            (_audioPlayer.audioSource as UriAudioSource?)?.uri.toString() !=
                url) {
          await _audioPlayer.setUrl(url);
        }
        _audioPlayer.play();
      } catch (e) {
        log("Error playing audio: $e");
      }
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MeetingProvider>(context);
    final meeting = provider.meetingDetails?.data.first;

    final meetingMinutes = meeting?.notes != null
        ? parseMeetingMinutes(meeting!.notes!)
        : null;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        toolbarHeight: 70,
        backgroundColor: AppColors.backgroundColor,
        title: Text(
          'Meeting Recording',
          style: AppTextStyles.boldHeadline.copyWith(fontSize: 24),
        ),
        iconTheme: IconThemeData(color: AppColors.blackColor),
        elevation: 0,
      ),
      body: provider.isLoadingDetails
          ? Center(child: CircularProgressIndicator())
          : provider.detailsError != null
          ? Center(child: Text(provider.detailsError!))
          : SingleChildScrollView(
              padding: EdgeInsets.all(30),
              child: Column(
                children: [
                  // Audio Player Container
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.myLightGrey,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Lottie.asset(
                          AppImages.musicLottie,
                          height: 150,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: Icon(Icons.skip_previous, size: 32),
                              onPressed: () {
                                _audioPlayer.seek(Duration.zero);
                              },
                              color: AppColors.blackColor,
                            ),
                            SizedBox(width: 20),
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppColors.darkBlue,
                              child: IconButton(
                                icon: Icon(
                                  isPlaying ? Icons.pause : Icons.play_arrow,
                                  size: 32,
                                  color: Colors.white,
                                ),
                                onPressed: () => togglePlayPause(
                                  "${AppStrings.baseUrl}${meeting?.audioRecordingUrl}",
                                ),
                              ),
                            ),
                            SizedBox(width: 20),
                            IconButton(
                              icon: Icon(Icons.skip_next, size: 32),
                              onPressed: () {
                                _audioPlayer.seek(
                                  _audioPlayer.position + Duration(seconds: 10),
                                );
                              },
                              color: AppColors.blackColor,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),

                  // Meeting Details Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.myLightGrey,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meeting?.title ?? 'Meeting Title',
                          style: AppTextStyles.boldHeadline.copyWith(
                            fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Duration: ${meeting?.meetingDuration ?? 0} mins',
                          style: AppTextStyles.semiBoldHeadline.copyWith(
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Location: ${meeting?.location ?? "Unknown"}',
                          style: AppTextStyles.semiBoldHeadline.copyWith(
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Recording Date: ${meeting != null ? DateTimeUtils.formatDate(meeting.meetingDate ?? 0) : ""}',
                          style: AppTextStyles.semiBoldHeadline.copyWith(
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          meetingMinutes != null
                              ? 'Notes:\nTitle: ${meetingMinutes.title}\nSummary: ${meetingMinutes.summary}\n\nKey Points:\n${meetingMinutes.keyPoints.join("\n")}\n\nActionables:\n${meetingMinutes.actionables.join("\n")}'
                              : 'Notes: No notes available.',
                          style: AppTextStyles.semiBoldHeadline.copyWith(
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class MeetingMinutes {
  final String title;
  final String summary;
  final List<String> keyPoints;
  final List<String> actionables;

  MeetingMinutes({
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.actionables,
  });
}

MeetingMinutes parseMeetingMinutes(String text) {
  String title = '';
  String summary = '';
  List<String> keyPoints = [];
  List<String> actionables = [];

  // Split sections by headers
  final lines = text.split('\n');
  String currentSection = '';

  for (var line in lines) {
    line = line.trim();
    if (line.isEmpty) continue;

    if (line.startsWith('**Title:**')) {
      currentSection = 'title';
      title = line.replaceFirst('**Title:**', '').trim();
    } else if (line.startsWith('**Summary:**')) {
      currentSection = 'summary';
      summary = line.replaceFirst('**Summary:**', '').trim();
    } else if (line.startsWith('**Key Points:**') ||
        line.startsWith('**Key Points:**')) {
      currentSection = 'keyPoints';
    } else if (line.startsWith('## Actionable Items:')) {
      currentSection = 'actionables';
    } else {
      // Append lines based on section
      switch (currentSection) {
        case 'summary':
          summary += ' ' + line;
          break;
        case 'keyPoints':
          if (line.startsWith('*')) {
            keyPoints.add(line.replaceFirst('*', '').trim());
          }
          break;
        case 'actionables':
          if (line.startsWith('*')) {
            actionables.add(line.replaceFirst('*', '').trim());
          }
          break;
      }
    }
  }

  return MeetingMinutes(
    title: title,
    summary: summary,
    keyPoints: keyPoints,
    actionables: actionables,
  );
}
