import 'dart:convert';

import 'dart:io';
import '../models/upload_result.dart';

import 'package:http/http.dart' as http;

class UploadService {
  final String baseUrl =
      "https://8imocfl68d.execute-api.us-east-1.amazonaws.com/UploadFiletoRekognition"; 

  /// Converts a File to Base64 string
  Future<String> _fileToBase64(File file) async {
    if (!await file.exists()) {
      throw Exception("File does not exist: ${file.path}");
    }
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }

  Future<UploadResult> uploadFile(File file) async {
  final url = Uri.parse("$baseUrl/upload-bytes"); // no /upload-bytes path
  try{
  // Convert file to base64
      final bytes = file.readAsBytesSync();
      String base64Image = base64Encode(bytes);
      print(base64Image);

  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: base64Image,
  );

  print("Response code: ${response.statusCode}");
  print("Response body: ${response.body}");

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return UploadResult.fromJson(data);
  } else {
    return UploadResult(
      extractedText: '',
      fileName: file.path.split('/').last,
      isSuccess: false,
    );
  }
}catch(e){
  print("Upload error: $e");
     return UploadResult(
        extractedText: '',
        fileName: file.path.split('/').last,
        isSuccess: false,
      );
  }
}


  UploadResult verifyPlainText(String text) {
    return UploadResult(extractedText: text, isSuccess: true);
  }
}
