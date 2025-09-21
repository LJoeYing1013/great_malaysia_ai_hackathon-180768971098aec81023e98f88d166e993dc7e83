import 'package:flutter/material.dart';
import 'package:great_malaysia_ai_hackathon/services/news_service.dart';
import '../models/news_item.dart';
import 'package:great_malaysia_ai_hackathon/routes/app_routes.dart';

class BeachNewsGrid extends StatefulWidget {
  const BeachNewsGrid({super.key});

  @override
  State<BeachNewsGrid> createState() => _BeachNewsGridState();
}

class _BeachNewsGridState extends State<BeachNewsGrid> {
  late Future<List<NewsItem>> futureNews;

  @override
  void initState() {
    super.initState();
    // Fetch news from DynamoDB via GraphQLService
    futureNews = NewsService().fetchNewsItems();
    print(futureNews);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<NewsItem>>(
      future: futureNews,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No news found"));
        }

        final List<NewsItem> newsList = snapshot.data!;
        print(newsList[1].confidence);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: newsList.map((NewsItem news) {
              return SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 18,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pushReplacementNamed(
                    AppRoutes.newsDetails,
                    arguments: news,
                  ),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image
                        
                          news.imageUrl !=null ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                            child: Image.network(
                              news.imageUrl!,
                              height: 100,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ): Image.asset('assets/images/no_image.jpg',  height: 100,
                              width: double.infinity,
                              fit: BoxFit.cover,),

                        // Content
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title
                              Text(
                                news.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),

                              // Label + Confidence
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: news.label == 1
                                          ? Colors.green[200]
                                          : Colors.red[200],
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      news.label == 1 ? "Trusted" : "Misleading",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: news.label == 1
                                            ? Colors.green[800]
                                            : Colors.red[800],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    "${(news.confidence * 100).toStringAsFixed(1)}%",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                  
                              // Likes + Comments
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.thumb_up, size: 16, color: Colors.blue),
                                      const SizedBox(width: 4),
                                      Text("${news.likes ?? 0}"),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.comment, size: 16, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text("${news.comments ?? 0}"),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
