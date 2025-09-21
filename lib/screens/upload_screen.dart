import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/upload_result.dart';
import '../services/upload_service.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _textController = TextEditingController();
  final _uploadService = UploadService();

  UploadResult? _result;
  bool _isLoading = false;

  void _onVerifyText(){
    setState(() {
      _result = _uploadService.verifyPlainText(_textController.text);
    });
  }
  Future<void> _handleFileUpload() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (picked != null && picked.files.single.path != null) {
      final file = File(picked.files.single.path!);

      setState(() => _isLoading = true);
      try{
      final result = await _uploadService.uploadFile(file);
      setState(()=>_result=result);
      } catch (e){
        print(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
  
        );
      } finally{
        setState(()=>_isLoading=false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Document")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: "Enter text",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _onVerifyText,
              child: const Text("Verify Text"),
            ),
            const Divider(height: 30),
            ElevatedButton.icon(
              onPressed: _handleFileUpload,
              icon: const Icon(Icons.upload_file),
              label: const Text("Upload PDF/Image"),
            ),
            const SizedBox(height: 20),
            if (_isLoading) const CircularProgressIndicator(),
            if (_result != null && !_isLoading) ...[
              const SizedBox(height: 20),
              Text(
                "Extracted Text:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(_result!.extractedText),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}