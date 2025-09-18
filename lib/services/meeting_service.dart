import 'dart:developer';
import 'package:dio/dio.dart';

import '../utils/app_colors.dart';

class MeetingService {
  final Dio _dio = Dio(BaseOptions());

  Future<String?> uploadAudioFile(String filePath) async {
    try {
      final audioFile = await MultipartFile.fromFile(
        filePath,
        filename: filePath.split("/").last,
      );

      final formData = FormData.fromMap({'file': audioFile});
      final response = await _dio.post(
        "${AppStrings.baseUrl}/files",
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        log("Upload success: ${response.data}");

        return response.data['data'] as String?;
      } else {
        log("Upload failed with status: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      log("Upload error: $e");
      return null;
    }
  }

  Future<bool> createMeeting({
    required String title,
    required int meetingDate,
    required int meetingDuration,
    required String audioUrl,
    required String location,
  }) async {
    try {
      final response = await _dio.post(
        "${AppStrings.baseUrl}/meetings",
        data: {
          "title": title,
          "location": location,
          "meeting_duration": meetingDuration,
          "audio_recording_url": audioUrl,
          "meeting_date": meetingDate,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        log("Meeting created: ${response.data}");
        return true;
      } else {
        log("Failed to create meeting: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      log("Create meeting error: $e");
      return false;
    }
  }
}
