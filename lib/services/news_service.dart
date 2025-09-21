import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_item.dart';

const String newsApiUrl =
    'https://wgzom5qfn5kwc3uou3ynqb7kxy0hzbef.lambda-url.us-east-1.on.aws/get_data';

class NewsService {
  /// Fetches news items from the Lambda API
  Future<List<NewsItem>> fetchNewsItems() async {
    final response = await http.get(
      Uri.parse(newsApiUrl),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      // Decode the JSON array directly
      final List<dynamic> decodedList = jsonDecode(response.body);

      // Map each JSON object to a NewsItem instance
      return decodedList.map((e) => NewsItem.fromJson(e)).toList();
    } else {
      throw Exception(
          'Failed to fetch news items. Status code: ${response.statusCode}');
    }
  }
}
