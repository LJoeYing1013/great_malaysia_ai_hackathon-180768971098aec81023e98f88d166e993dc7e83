import 'package:flutter/material.dart';
import 'package:great_malaysia_ai_hackathon/widgets/beach_news_grid.dart';
import 'package:great_malaysia_ai_hackathon/widgets/category_buttons.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';


import '../controllers/fake_news_detection_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/accessibility_settings_modal.dart';

class NewsList extends StatefulWidget {
  const NewsList({super.key});

  @override
  State<NewsList> createState() => _NewsListState();
}

class _NewsListState extends State<NewsList> {
  static const accessibilityChannel = MethodChannel("accessibility_channel");
  bool isDetectionEnabled = false;

  Future<void> _toggleDetection(bool value) async {
    if (value) {
      // Open accessibility settings
      await accessibilityChannel.invokeMethod("openAccessibilitySettings");

      // Delay to allow user to act
      await Future.delayed(const Duration(seconds: 2));

      // Check status
      final bool enabled =
          await accessibilityChannel.invokeMethod("isAccessibilityEnabled") ?? false;

      if (enabled) {
        await FakeNewsDetectionController.enableDetection(true);
        setState(() => isDetectionEnabled = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Fake news detection ENABLED")),
        );
      } else {
        setState(() => isDetectionEnabled = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enable Accessibility to start detection")),
        );
      }
    } else {
      await FakeNewsDetectionController.enableDetection(false);
      setState(() => isDetectionEnabled = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fake news detection DISABLED")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 70,
        title: const Text(
          'Hello, Yinxuan',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: 21,
          ),
        ),
        actions: [
          const CircleAvatar(
            backgroundImage: AssetImage('assets/images/profile_pic.jpeg'),
          ),
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => const AccessibilitySettingsModal(),
              );
            },
            icon: const Icon(Icons.settings, size: 30),
          ),
        ],
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: "Check",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xffC35D2F),
                          fontSize: 25,
                        ),
                      ),
                      const TextSpan(
                        text: " It. ",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 25,
                        ),
                      ),
                       const TextSpan(
                        text: "Trust",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xffC35D2F),
                          fontSize: 25,
                        ),
                      ),
                      const TextSpan(
                        text: " It. ",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 25,
                        ),
                      ),
                       const TextSpan(
                        text: "\nFaktify",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xffC35D2F),
                          fontSize: 25,
                        ),
                      ),
                      const TextSpan(
                        text: " It. ",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 25,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  decoration: InputDecoration(
                    hintText: "Search",
                    suffixIcon: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xffEB9B68),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.search),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                CategoryButtons(),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(children: const [BeachNewsGrid()]),
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Example action
          Navigator.pushNamed(context, AppRoutes.upload);
        },
        backgroundColor: const Color(0xffC35D2F),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }
}
