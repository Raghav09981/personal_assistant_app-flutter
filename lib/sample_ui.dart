import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';

class AudioUploadScreen extends StatefulWidget {
  const AudioUploadScreen({super.key});

  @override
  State<AudioUploadScreen> createState() => _AudioUploadScreenState();
}

class _AudioUploadScreenState extends State<AudioUploadScreen> {
  String? selectedFilePath;
  PlatformFile? pickedFile;
  bool isUploading = false;
  double uploadProgress = 0;

  void selectAudioFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        pickedFile = result.files.first;
        selectedFilePath = result.files.first.path;
      });
    }
  }

  Future<void> uploadAudioFile() async {
    if (selectedFilePath == null && pickedFile == null) return;

    setState(() {
      isUploading = true;
      uploadProgress = 0;
    });

    try {
      MultipartFile audioFile;

      if (kIsWeb) {
        audioFile = MultipartFile.fromBytes(
          pickedFile!.bytes!,
          filename: pickedFile!.name,
        );
      } else {
        audioFile = await MultipartFile.fromFile(
          selectedFilePath!,
          filename: 'myRecording.wav',
        );
      }

      FormData formData = FormData.fromMap({
        'file': audioFile,
      });

      Dio dio = Dio();
      Response response = await dio.post(
        'http://127.0.0.1:8080/files',
        data: formData,
        onSendProgress: (sent, total) {
          setState(() {
            uploadProgress = sent / total;
          });
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        log('Upload success: ${response.data}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload successful!')),
        );
      } else {
        log('Upload failed: ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed')),
        );
      }
    } catch (e) {
      log('Upload error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload error: $e')),
      );
    } finally {
      setState(() {
        isUploading = false;
        uploadProgress = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Audio File Upload')),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: selectAudioFile,
              child: Text('Select Audio File'),
            ),
            SizedBox(height: 10),
            Text(
              selectedFilePath ?? 'No file selected',
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: isUploading ? null : uploadAudioFile,
              child: Text('Upload Audio'),
            ),
            SizedBox(height: 20),
            if (isUploading)
              LinearProgressIndicator(value: uploadProgress),
          ],
        ),
      ),
    );
  }
}