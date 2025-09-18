import 'package:meeting_assistant/models/meeting_data_model.dart';
import 'package:meeting_assistant/utils/app_colors.dart';
import '../networking/api_response.dart';
import '../services/api_service.dart';

class MeetingAssistantRepo {
  final apiService = ApiService();

  MeetingAssistantRepo._internal();

  static final MeetingAssistantRepo _instance =
      MeetingAssistantRepo._internal();

  factory MeetingAssistantRepo() {
    return _instance;
  }

  Future<ApiResponse<MeetingDataModel>> fetchMeetings() async {
    final result = await apiService.request<MeetingDataModel>(
      url: "${AppStrings.baseUrl}/meetings",
      requestType: RequestType.get,
      decoder: (data) => MeetingDataModel.fromJson(data),
    );
    return result;
  }

  Future<ApiResponse<MeetingDataModel>> fetchMeetingsDetails({
    String? id,
  }) async {
    final result = await apiService.request<MeetingDataModel>(
      url: "${AppStrings.baseUrl}/meetings/$id",
      requestType: RequestType.get,
      decoder: (data) => MeetingDataModel.fromJson(data),
    );
    return result;
  }
}
