import 'dart:convert';
import 'package:http/http.dart' as http;

class SentimentService {
  final String apiUrl =
      "https://ctjh8zgkfd.execute-api.us-east-1.amazonaws.com/sentiment-stage/sentiment"; // your API URL

  Future<Map<String, dynamic>> analyzeSentiment(
      String text, String language) async {
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": text, "language": language}),
      );

      if (response.statusCode == 200) {
        // Lambda returns {"statusCode":200, "body":"{...}"}
        final decoded = jsonDecode(response.body);

        // if your Lambda double-encodes the body, parse again
        if (decoded["body"] is String) {
          return jsonDecode(decoded["body"]);
        } else {
          return decoded;
        }
      } else {
        throw Exception(
            "Error: ${response.statusCode}, ${response.body}");
      }
    } catch (e) {
      throw Exception("Failed to call API: $e");
    }
  }
}
