import 'dart:convert';

MeetingDataModel meetingDataModelFromJson(String str) =>
    MeetingDataModel.fromJson(json.decode(str));

String meetingDataModelToJson(MeetingDataModel data) =>
    json.encode(data.toJson());

class MeetingDataModel {
  final List<MeetingData> data;
  final String? message;
  final int? statusCode;

  MeetingDataModel({this.data = const [], this.message, this.statusCode});

  MeetingDataModel copyWith({
    List<MeetingData>? data,
    String? message,
    int? statusCode,
  }) => MeetingDataModel(
    data: data ?? this.data,
    message: message ?? this.message,
    statusCode: statusCode ?? this.statusCode,
  );

  factory MeetingDataModel.fromJson(Map<String, dynamic> json) =>
      MeetingDataModel(
        data: json["data"] == null
            ? []
            : List<MeetingData>.from(
                json["data"].map((x) => MeetingData.fromJson(x)),
              ),
        message: json["message"],
        statusCode: json["statusCode"],
      );

  Map<String, dynamic> toJson() => {
    "data": data.map((x) => x.toJson()).toList(),
    "message": message,
    "statusCode": statusCode,
  };
}

class MeetingData {
  final String? title;
  final int? meetingDate; // epoch millis
  final int? meetingDuration;
  final String? location;
  final String? audioRecordingUrl;
  final String? id;
  final String? notes;
  final bool isArchived;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MeetingData({
    this.title,
    this.meetingDate,
    this.meetingDuration,
    this.location,
    this.audioRecordingUrl,
    this.id,
    this.notes,
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
  });

  MeetingData copyWith({
    String? title,
    int? meetingDate,
    int? meetingDuration,
    String? location,
    String? audioRecordingUrl,
    String? id,
    String? notes,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MeetingData(
    title: title ?? this.title,
    meetingDate: meetingDate ?? this.meetingDate,
    meetingDuration: meetingDuration ?? this.meetingDuration,
    location: location ?? this.location,
    audioRecordingUrl: audioRecordingUrl ?? this.audioRecordingUrl,
    id: id ?? this.id,
    notes: notes ?? this.notes,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  factory MeetingData.fromJson(Map<String, dynamic> json) => MeetingData(
    title: json["title"],
    meetingDate: json["meeting_date"],
    meetingDuration: json["meeting_duration"],
    location: json["location"],
    audioRecordingUrl: json["audio_recording_url"],
    id: json["id"],
    notes: json["notes"],
    isArchived: json["is_archived"] ?? false,
    createdAt: json["created_at"] != null
        ? DateTime.tryParse(json["created_at"])
        : null,
    updatedAt: json["updated_at"] != null
        ? DateTime.tryParse(json["updated_at"])
        : null,
  );

  Map<String, dynamic> toJson() => {
    "title": title,
    "meeting_date": meetingDate,
    "meeting_duration": meetingDuration,
    "location": location,
    "audio_recording_url": audioRecordingUrl,
    "id": id,
    "notes": notes,
    "is_archived": isArchived,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}
