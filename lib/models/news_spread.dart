// import 'package:great_malaysia_ai_hackathon/models/news_item.dart';

// class NewsSpread {
//   final String newsId; // links to NewsItem.id
//   final Map<String, int> platformShares; // total shares per platform
//   final List<MonthlySpread> monthlyShares; // for line chart

//   NewsSpread({
//     required this.newsId,
//     required this.platformShares,
//     required this.monthlyShares,
//   });

//   factory NewsSpread.fromJson(Map<String, dynamic> json) {
//     // Parse platformShares safely
//     final rawShares = json['platformShares'] as Map<String, dynamic>? ?? {};
//     final parsedShares = <String, int>{};
//     rawShares.forEach((key, value) {
//       if (value != null) {
//         parsedShares[key] = int.tryParse(value.toString()) ?? 0;
//       } else {
//         parsedShares[key] = 0;
//       }
//     });

//     // Parse monthlyShares safely
//     final monthlyJson = json['monthlyShares']?['items'] as List<dynamic>? ?? [];
//     final monthly = monthlyJson
//         .map((m) => MonthlySpread.fromJson(m as Map<String, dynamic>))
//         .toList();

//     return NewsSpread(
//       newsId: json['newsItemId']?.toString() ?? '',
//       platformShares: parsedShares,
//       monthlyShares: monthly,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'newsId': newsId,
//       'platformShares': platformShares,
//       'monthlyShares': monthlyShares.map((m) => m.toJson()).toList(),
//     };
//   }
// }

// class MonthlySpread {
//   final DateTime month;
//   final int shares;

//   MonthlySpread({required this.month, required this.shares});

//   factory MonthlySpread.fromJson(Map<String, dynamic> json) {
//     return MonthlySpread(
//       month: DateTime.tryParse(json['month']?.toString() ?? '') ?? DateTime.now(),
//       shares: NewsItem.parseInt(json['shares']),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'month': month.toIso8601String(),
//       'shares': shares,
//     };
//   }
// }