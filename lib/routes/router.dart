import 'package:flutter/material.dart';
import 'package:great_malaysia_ai_hackathon/models/news_item.dart';
import 'package:great_malaysia_ai_hackathon/screens/news_details.dart';
import 'package:great_malaysia_ai_hackathon/screens/upload_screen.dart';
import 'package:provider/provider.dart';
import '../routes/app_routes.dart';
import '../screens/news_list.dart';
import '../screens/sentiment_page.dart';
import '../screens/heatmap_spread_screen.dart';

Route<dynamic> onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case '/':
    case AppRoutes.newsList:
      return MaterialPageRoute(builder: (_) => const NewsList());
    case AppRoutes.upload:
    return MaterialPageRoute(builder: (_) => const UploadScreen());
    // case AppRoutes.spreadNetwork:
    //   return MaterialPageRoute(builder: (_) => const SpreadNetworkScreen());
    case AppRoutes.heatmap:
    final args = settings.arguments;
      if (args is NewsItem) {
        return MaterialPageRoute(
          builder: (_) => HeatmapSpreadScreen(news: args),
        );
      } else {
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
              body: Center(child: Text('Invalid arguments for detail screen'))),
        );
      }

    case AppRoutes.newsDetails:
      // Expecting arguments to be passed (e.g., NewsItem or newsId)
      final args = settings.arguments;
      if (args is NewsItem) {
        return MaterialPageRoute(
          builder: (_) => NewsDetails(news: args),
        );
      } else {
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
              body: Center(child: Text('Invalid arguments for detail screen'))),
        );
      }
    
    case AppRoutes.sentiment:
      return MaterialPageRoute(builder: (_) => const SentimentPage());


    default:
      return MaterialPageRoute(
        builder: (_) => const Scaffold(body: Center(child: Text('Not Found'))),
      );
  }
}




