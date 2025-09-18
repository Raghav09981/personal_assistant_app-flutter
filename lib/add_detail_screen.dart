import 'package:flutter/material.dart';
import 'package:meeting_assistant/recording_screen.dart';
import 'package:meeting_assistant/utils/app_colors.dart';
import 'package:meeting_assistant/utils/text_style.dart';
import 'package:meeting_assistant/utils/validations.dart';

class AddMeetingDetailsScreen extends StatefulWidget {
  const AddMeetingDetailsScreen({super.key});

  @override
  State<StatefulWidget> createState() => _AddMeetingDetailsScreenState();
}

class _AddMeetingDetailsScreenState extends State<AddMeetingDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  String meetingTitle = '';
  String location = '';
  TimeOfDay selectedTime = TimeOfDay.now();

  void proceedToRecording() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RecordingScreen(
            meetingTitle: meetingTitle,
            location: location,
            time: selectedTime.format(context),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: AppColors.backgroundColor,
        title: Text(
          'Add Meeting Details',
          style: AppTextStyles.boldHeadline.copyWith(fontSize: 24),
        ),
        iconTheme: IconThemeData(color: AppColors.blackColor),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Meeting Title Field
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Meeting Title',
                  labelStyle: TextStyle(color: AppColors.darkBlue),
                  filled: true,
                  fillColor: AppColors.myLightGrey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: AppTextStyles.semiBoldHeadline.copyWith(fontSize: 16),
                validator: (value) => Validations.meetingTitleValidator(value),
                onSaved: (value) => meetingTitle = value!,
              ),
              SizedBox(height: 20),

              // Location Field
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Location',
                  labelStyle: TextStyle(color: AppColors.darkBlue),
                  filled: true,
                  fillColor: AppColors.myLightGrey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: AppTextStyles.semiBoldHeadline.copyWith(fontSize: 16),
                validator: (value) => Validations.locationValidator(value),
                onSaved: (value) => location = value!,
              ),
              SizedBox(height: 20),

              // Time Picker Row
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.myLightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Selected Time: ${selectedTime.format(context)}',
                      style: AppTextStyles.semiBoldHeadline.copyWith(
                        fontSize: 16,
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        TimeOfDay? picked = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                        );
                        if (picked != null) {
                          if (Validations.isTimeValid(picked)) {
                            setState(() => selectedTime = picked);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Your meeting cannot be in the past",
                                ),
                              ),
                            );
                          }
                        }
                      },
                      child: Text(
                        'Select Time',
                        style: AppTextStyles.semiBoldHeadline.copyWith(
                          color: AppColors.backgroundColor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  backgroundColor: AppColors.darkBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: proceedToRecording,
                child: Text(
                  'Next: Record Audio',
                  style: AppTextStyles.boldHeadline.copyWith(
                    fontSize: 18,
                    color: AppColors.backgroundColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
