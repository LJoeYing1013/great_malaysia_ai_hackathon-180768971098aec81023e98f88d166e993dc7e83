class UploadResult {
  final String extractedText;
  final String? fileName;
  final bool isSuccess;

  UploadResult({
    required this.extractedText,
    this.fileName,
    this.isSuccess = true,
  });

  factory UploadResult.fromJson(Map<String, dynamic> json) {
    return UploadResult(
      extractedText: json['extractedText'] ?? '',
      fileName: json['fileName'],
      isSuccess: json['isSuccess'] ?? true,
    );
  }
}
