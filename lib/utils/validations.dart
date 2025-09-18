import 'package:flutter/material.dart';

class Validations {
  static String? meetingTitleValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Meeting title is required';
    }
    if (value.trim().length < 3) return 'Title must be at least 3 characters';
    if (value.trim().length > 50) return 'Title cannot exceed 50 characters';
    final regex = RegExp(r'^[a-zA-Z0-9 ]+$');
    if (!regex.hasMatch(value.trim())) {
      return 'Only letters, numbers, and spaces allowed';
    }
    return null;
  }

  // Location Validator
  static String? locationValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Location is required';
    if (value.trim().length < 3) {
      return 'Location must be at least 3 characters';
    }
    if (value.trim().length > 50) return 'Location cannot exceed 50 characters';
    return null;
  }

  // Time Validator
  static bool isTimeValid(TimeOfDay time) {
    final now = TimeOfDay.now();
    if (time.hour < now.hour) return false;
    if (time.hour == now.hour && time.minute < now.minute) return false;
    return true;
  }
}
