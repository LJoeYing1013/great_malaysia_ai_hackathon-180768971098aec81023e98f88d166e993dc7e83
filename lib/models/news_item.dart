import 'dart:convert';

class NewsItem {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final int likes;
  final int comments;
  final int label; // 1 = Trusted, 0 = Misleading
  final double confidence;
  final String source;
  final String advice;
  final String sentiment;
  final String summarisation;
  final DateTime timestamp;
  final bool isRegulated;
  final List<NewsSpread> spreads;

  NewsItem({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    this.likes = 0,
    this.comments = 0,
    this.label = 0,
    this.confidence = 0.0,
    this.source = 'Unknown',
    this.advice = '',
    this.sentiment = 'Neutral',
    this.summarisation = '',
    DateTime? timestamp,
    this.isRegulated = false,
    this.spreads = const [],
  }) : timestamp = timestamp ?? DateTime.now();

  // Safe parsing helpers
  static int parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static bool parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) return value.toLowerCase() == 'true';
    return false;
  }

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    // Parse spreads safely
    final spreadsRaw = json['spreads'];
    final spreadsJsonList = spreadsRaw is Map
        ? spreadsRaw['items'] as List<dynamic>? ?? []
        : spreadsRaw is List
            ? spreadsRaw
            : [];
    final spreads = spreadsJsonList.map((item) {
      Map<String, dynamic> map;
      if (item is String) {
        try {
          map = jsonDecode(item) as Map<String, dynamic>;
        } catch (_) {
          map = {};
        }
      } else if (item is Map) {
        map = Map<String, dynamic>.from(item);
      } else {
        map = {};
      }
      return NewsSpread.fromJson(map);
    }).toList();

    return NewsItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'No Title',
      description: json['description']?.toString() ?? '',
      imageUrl: (json['imageUrl']?.toString().isNotEmpty ?? false)
          ? json['imageUrl'].toString()
          : null,
      likes: parseInt(json['likes']),
      comments: parseInt(json['comments']),
      label: parseInt(json['label']),
      confidence: parseDouble(json['confidence']),
      source: json['source']?.toString() ?? 'Unknown',
      advice: json['advice']?.toString() ?? '',
      sentiment: json['sentiment']?.toString() ?? 'Neutral',
      summarisation: json['summarisation']?.toString() ?? '',
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      isRegulated: parseBool(json['isRegulated']),
      spreads: spreads,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'likes': likes,
      'comments': comments,
      'label': label,
      'confidence': confidence,
      'source': source,
      'advice': advice,
      'sentiment': sentiment,
      'summarisation': summarisation,
      'timestamp': timestamp.toIso8601String(),
      'isRegulated': isRegulated,
      'spreads': spreads.map((s) => s.toJson()).toList(),
    };
  }
}

class NewsSpread {
  final String newsId;
  final Map<String, int> platformShares;
  final List<MonthlySpread> monthlyShares;

  NewsSpread({
    required this.newsId,
    required this.platformShares,
    required this.monthlyShares,
  });

  factory NewsSpread.fromJson(Map<String, dynamic> json) {
    // Decode platformShares safely
    Map<String, dynamic> rawShares = {};
    final platformSharesRaw = json['platformShares'];
    if (platformSharesRaw != null) {
      if (platformSharesRaw is String) {
        try {
          rawShares = Map<String, dynamic>.from(jsonDecode(platformSharesRaw));
        } catch (_) {
          rawShares = {};
        }
      } else if (platformSharesRaw is Map) {
        rawShares = Map<String, dynamic>.from(platformSharesRaw);
      }
    }
    final parsedShares = <String, int>{};
    rawShares.forEach((key, value) {
      parsedShares[key.toString()] = NewsItem.parseInt(value);
    });

    // Parse monthlyShares safely
    final monthlyRaw = json['monthlyShares'];
    final monthlyJsonList = monthlyRaw is Map
        ? monthlyRaw['items'] as List<dynamic>? ?? []
        : monthlyRaw is List
            ? monthlyRaw
            : [];
    final monthly = monthlyJsonList.map((item) {
      Map<String, dynamic> map;
      if (item is String) {
        try {
          map = jsonDecode(item) as Map<String, dynamic>;
        } catch (_) {
          map = {};
        }
      } else if (item is Map) {
        map = Map<String, dynamic>.from(item);
      } else {
        map = {};
      }
      return MonthlySpread.fromJson(map);
    }).toList();

    return NewsSpread(
      newsId: json['newsItemId']?.toString() ?? '',
      platformShares: parsedShares,
      monthlyShares: monthly,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'newsId': newsId,
      'platformShares': platformShares,
      'monthlyShares': monthlyShares.map((m) => m.toJson()).toList(),
    };
  }
}

class MonthlySpread {
  final DateTime month;
  final int shares;

  MonthlySpread({required this.month, required this.shares});

  factory MonthlySpread.fromJson(Map<String, dynamic> json) {
    return MonthlySpread(
      month: DateTime.tryParse(json['month']?.toString() ?? '') ?? DateTime.now(),
      shares: NewsItem.parseInt(json['shares']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'month': month.toIso8601String(),
      'shares': shares,
    };
  }
}
