import 'package:flutter/material.dart';
import '../models/meeting_data_model.dart';
import '../repo/meeting_assistant_repo.dart';

class MeetingProvider extends ChangeNotifier {
  // Existing variables for meetings list
  MeetingDataModel? _meetingData;
  bool _isLoading = false;
  String? _error;

  MeetingDataModel? get meetingData => _meetingData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final MeetingAssistantRepo _repo = MeetingAssistantRepo();

  // Method to fetch list of meetings
  Future<void> fetchMeetings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _repo.fetchMeetings();
    if (response.isSuccess) {
      _meetingData = response.data;
    } else {
      _error = response.error  ?? "Something went wrong";
    }

    _isLoading = false;
    notifyListeners();
  }

  // ---------------------------
  // New variables for meeting details
  MeetingDataModel? _meetingDetails;
  bool _isLoadingDetails = false;
  String? _detailsError;

  MeetingDataModel? get meetingDetails => _meetingDetails;
  bool get isLoadingDetails => _isLoadingDetails;
  String? get detailsError => _detailsError;

  // Method to fetch single meeting details
  Future<void> fetchMeetingDetails(String id) async {
    _isLoadingDetails = true;
    _detailsError = null;
    notifyListeners();

    try {
      final response = await _repo.fetchMeetingsDetails(id: id);
      if (response.isSuccess) {
        _meetingDetails = response.data;
      } else {
        _detailsError = response.error ?? "Something went wrong";
      }
    } catch (e) {
      _detailsError = e.toString();
    }

    _isLoadingDetails = false;
    notifyListeners();
  }
}