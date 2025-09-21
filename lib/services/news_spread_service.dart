import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:great_malaysia_ai_hackathon/models/news_item.dart';

class NewsSpreadService {
  // Load JSON from assets
  Future<List<Map<String, dynamic>>> loadNewsSpreadJson() async {
    final data = await rootBundle.loadString('assets/json/news_spread.json');
    final jsonResult = json.decode(data) as List<dynamic>;
    return jsonResult.cast<Map<String, dynamic>>();
  }

  // Fetch spread for a specific newsId
  Future<NewsSpread> fetchNewsSpread(String newsId) async {
    final jsonList = await loadNewsSpreadJson();

    final jsonItem = jsonList.firstWhere(
      (item) => item['newsId'] == newsId,
      orElse: () => {
        "newsId": newsId,
        "platformShares": {},
        "monthlyShares": [],
      },
    );

    return NewsSpread.fromJson(jsonItem);
  }
}
