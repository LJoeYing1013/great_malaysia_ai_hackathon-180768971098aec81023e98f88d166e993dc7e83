import 'package:flutter/material.dart';
import 'package:great_malaysia_ai_hackathon/models/news_item.dart';
import 'package:great_malaysia_ai_hackathon/routes/app_routes.dart';
import 'package:great_malaysia_ai_hackathon/widgets/network_graph.dart';
import 'package:great_malaysia_ai_hackathon/widgets/spreading_line_chart.dart';


class HeatmapSpreadScreen extends StatelessWidget {
  final NewsItem news;
 const HeatmapSpreadScreen({super.key, required this.news});
  

  @override
  Widget build(BuildContext context) {
    // Mock NewsSpread
    final mockSpread = NewsSpread(
      newsId: "news_001",
      platformShares: {
        'Twitter': 80,
        'Facebook': 120,
        'Reddit': 40,
        'Telegram': 50,
      },
      monthlyShares: List.generate(
        12,
        (index) => MonthlySpread(
          month: DateTime(2025, index + 1, 1),
          shares: [12, 25, 18, 30, 22, 35, 28, 40, 32, 38, 27, 45][index],
        ),
      ),
    );

    final totalSources = mockSpread.platformShares.length;
    final newsTitle = "AI Misinformation Trends 2025";

    // Convert MonthlySpread to map for line chart
    final monthlyData = mockSpread.monthlyShares
        .map((m) => {'month': m.month.month.toString(), 'shares': m.shares})
        .toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(

        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pushNamed(
            context,
            AppRoutes.newsDetails,
            arguments: news
          ),
        ),
        title: const Text(
          "Spread Analysis",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromARGB(255, 243, 227, 185),
                  Color.fromARGB(255, 253, 247, 229),
                  Color.fromARGB(255, 246, 245, 241),
                  Colors.white,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: NetworkGraph(
                        spread: mockSpread.platformShares,
                        newsTitle: news.title,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.25,
            minChildSize: 0.2,
            maxChildSize: 0.6,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 3,
                    ),
                  ],
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        newsTitle,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$totalSources sources (media) found',
                        style: const TextStyle(fontSize: 15),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: mockSpread.platformShares.keys
                            .map((source) => Chip(
                                  label: Text(source),
                                  backgroundColor:
                                      const Color(0xffF3D18B),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      // Row(
                      //   children: [
                      //     Container(
                      //       height: 40,
                      //       width: 150,
                      //       decoration: const BoxDecoration(
                      //         color: Color(0xffF89D3C),
                      //         borderRadius:
                      //             BorderRadius.all(Radius.circular(20)),
                      //       ),
                      //       child: const Center(
                      //         child: Text(
                      //           "Bot amplified",
                      //           style: TextStyle(
                      //             color: Colors.white,
                      //             fontSize: 15,
                      //           ),
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      const SizedBox(height: 25),
                      const Text(
                        'Spreading Line Chart',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(
                        height: 200,
                        width: double.infinity,
                        child: SpreadingLineChart(
                          data: monthlyData,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
