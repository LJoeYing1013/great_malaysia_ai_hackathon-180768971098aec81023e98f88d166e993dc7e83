import 'package:flutter/material.dart';
import '../services/sentiment_service.dart';

class SentimentPage extends StatefulWidget {
  const SentimentPage({super.key});

  @override
  State<SentimentPage> createState() => _SentimentPageState();
}

class _SentimentPageState extends State<SentimentPage> {
  final _controller = TextEditingController();
  final _service = SentimentService();
  String? _sentiment;
  bool _loading = false;

  void _analyze() async {
    setState(() {
      _loading = true;
      _sentiment = null;
    });

    try {
      final result = await _service.analyzeSentiment(_controller.text, "en");
      setState(() {
        _sentiment = "Sentiment: ${result['Sentiment']}\n\n"
            "Scores:\n"
            "Positive: ${result['SentimentScore']['Positive']}\n"
            "Negative: ${result['SentimentScore']['Negative']}\n"
            "Neutral: ${result['SentimentScore']['Neutral']}\n"
            "Mixed: ${result['SentimentScore']['Mixed']}";
      });
    } catch (e) {
      setState(() {
        _sentiment = "Error: $e";
      });
    }

    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sentiment Analysis")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Enter text",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _analyze,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Analyze"),
            ),
            const SizedBox(height: 20),
            if (_sentiment != null)
              Text(
                _sentiment!,
                style: const TextStyle(fontSize: 16),
              ),
          ],
        ),
      ),
    );
  }
}
