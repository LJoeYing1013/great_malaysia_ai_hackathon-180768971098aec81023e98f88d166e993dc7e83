import 'package:flutter/material.dart';
import 'package:great_malaysia_ai_hackathon/models/news_item.dart';
import 'package:great_malaysia_ai_hackathon/routes/app_routes.dart';
import 'package:great_malaysia_ai_hackathon/widgets/community_feedback.dart';
import 'package:intl/intl.dart';

import '../services/sentiment_service.dart';

class NewsDetails extends StatefulWidget {
  final NewsItem news;

  const NewsDetails({super.key, required this.news});

  @override
  State<NewsDetails> createState() => _NewsDetailsState();
}

class _NewsDetailsState extends State<NewsDetails> {
  late NewsItem selectedNews;

  final SentimentService _service = SentimentService();
  String? _sentimentResult;
  bool _loadingSentiment = false;

  // void _analyzeSentiment() async {
  //     setState(() {
  //       _loadingSentiment = true;
  //     });

  //     try {
  //       final result = await _service.analyzeSentiment(selectedNews.description, "en");

  //       // Pick the sentiment with the highest score
  //       final scores = Map<String, double>.from(result['SentimentScore']);
  //       final bestSentiment = scores.entries.reduce((a, b) => a.value > b.value ? a : b).key;

  //       setState(() {
  //         _sentimentResult = bestSentiment; // e.g. NEGATIVE / POSITIVE / NEUTRAL / MIXED
  //       });
  //     } catch (e) {
  //       setState(() {
  //         _sentimentResult = "Error";
  //       });
  //     }

  //     setState(() {
  //       _loadingSentiment = false;
  //     });
  //   }

  @override
  void initState() {
    super.initState();
    selectedNews = widget.news;
    // _analyzeSentiment();
  }

  Color getSentimentColor(String sentiment) {
    switch (sentiment.toLowerCase()) {
      case "positive":
        return Colors.green;
      case "negative":
        return Colors.red;
      case "neutral":
        return Colors.grey;
      case "mixed":
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  IconData getSentimentIcon(String sentiment) {
    switch (sentiment.toLowerCase()) {
      case "positive":
        return Icons.thumb_up;
      case "negative":
        return Icons.thumb_down;
      case "neutral":
        return Icons.remove;
      case "mixed":
        return Icons.autorenew;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pushNamed(
            context,
            AppRoutes.newsList,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            selectedNews.imageUrl !=null? Image.network(
              selectedNews.imageUrl!,
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
            ): Image.asset('assets/images/no_image.jpg',  height: 250,
              width: double.infinity,
              fit: BoxFit.cover,),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18.0,
                vertical: 15,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Date + Confidence
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedNews.title,
                              style: const TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              DateFormat(
                                'dd MMM yyyy hh:mm a',
                              ).format(selectedNews.timestamp.toLocal()),
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            "${(selectedNews.confidence * 100).floor()}%",
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            "Confidence",
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Source
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFDC80),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        selectedNews.source,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Description
                  Text(
                    selectedNews.description,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(
                            0,
                            3,
                          ), // changes position of shadow
                        ),
                      ],
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            "Verification Overview",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Column(
                            children: [
                              // Trust / Label
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Trust",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 250,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selectedNews.label == "Trusted"
                                          ? Colors.green[300]
                                          : Colors.orange[300],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          selectedNews.label == 1
                                              ? Icons.thumb_up
                                              : Icons.warning,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          selectedNews.label.toString() == "1"
                                              ? "Trusted"
                                              : "Misleading",
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),
                              // Regulation
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Regulation",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 250,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selectedNews.isRegulated
                                          ? Colors.green[200]
                                          : Colors.red[200],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          selectedNews.isRegulated
                                              ? Icons.verified
                                              : Icons.cancel,
                                          size: 16,
                                          color: selectedNews.isRegulated
                                              ? Colors.green[800]
                                              : Colors.red[800],
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          selectedNews.isRegulated
                                              ? "Regulated"
                                              : "Unregulated",
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: selectedNews.isRegulated
                                                ? Colors.green[800]
                                                : Colors.red[800],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // Sentiment
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Sentiment",

                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  
                                  Container(
                                    width: 250,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: getSentimentColor(
                                        selectedNews.sentiment,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          getSentimentIcon(
                                            selectedNews.sentiment,
                                          ),
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          selectedNews.sentiment,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12),

                  // if (_loadingSentiment)
                  //   const CircularProgressIndicator()
                  // else if (_sentimentResult != null)
                  //   Text(
                  //     "$_sentimentResult",
                  //     style: const TextStyle(
                  //       fontSize: 16,
                  //       fontWeight: FontWeight.bold,
                  //       color: Colors.blue,
                  //     ),
                  //   ),

                  // Regulation & Sentiment Row as expanded labels
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(
                            0,
                            3,
                          ), // changes position of shadow
                        ),
                      ],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Summarisation",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            selectedNews.summarisation,
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(
                            0,
                            3,
                          ), // changes position of shadow
                        ),
                      ],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Advice",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            selectedNews.advice,
                            style: TextStyle(fontSize: 14),
                          ),

                          SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xffC35D2F),
                        padding: EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () =>
                          Navigator.of(context).pushReplacementNamed(
                            AppRoutes.heatmap,
                            arguments: selectedNews,
                          ),
                      child: Text(
                        "View Spread",

                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),
                  const Divider(height: 30, thickness: 1.5),
                  CommunityFeedback(
                    likes: selectedNews.likes,
                    comments: selectedNews.comments,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
