import 'package:flutter/material.dart';
import '../controllers/fake_news_detection_controller.dart';

class AccessibilitySettingsModal extends StatefulWidget {
  const AccessibilitySettingsModal({super.key});

  @override
  State<AccessibilitySettingsModal> createState() =>
      _AccessibilitySettingsModalState();
}

class _AccessibilitySettingsModalState
    extends State<AccessibilitySettingsModal> {
  bool isDetectionEnabled = false;
  bool isAccessibilityEnabled = false;
  bool _isWorking = false;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final detection = await FakeNewsDetectionController.isDetectionEnabled();
    final accessibility = await FakeNewsDetectionController.isAccessibilityEnabled();
    setState(() {
      isAccessibilityEnabled = accessibility;
      isDetectionEnabled = detection && accessibility;
    });
  }

  // When user tries to enable, open settings and poll for status (giving user time)
  Future<void> _onToggle(bool value) async {
    if (value) {
      // If accessibility already enabled -> simply enable detection
      final already = await FakeNewsDetectionController.isAccessibilityEnabled();
      if (!already) {
        // open settings and wait/poll for status change
        await FakeNewsDetectionController.openAccessibilitySettings();

        // poll for up to 12 seconds for user to enable service (1s interval)
        setState(() { _isWorking = true; });
        bool enabled = false;
        for (int i=0; i<12; i++) {
          await Future.delayed(const Duration(seconds: 1));
          enabled = await FakeNewsDetectionController.isAccessibilityEnabled();
          if (enabled) break;
        }
        setState(() { _isWorking = false; });

        if (!enabled) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Please enable the Accessibility service to start detection"))
          );
          await _loadStatus();
          return;
        }
      }
      // now enable detection
      await FakeNewsDetectionController.enableDetection(true);
      await _loadStatus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Fake news detection ENABLED"))
      );
    } else {
      await FakeNewsDetectionController.enableDetection(false);
      await _loadStatus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Fake news detection DISABLED"))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text("Accessibility Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text("Enable Fake News Detection"),
          subtitle: Text(isAccessibilityEnabled ? "Accessibility service is ON" : "Accessibility service is OFF"),
          value: isDetectionEnabled,
          onChanged: _isWorking ? null : _onToggle,
        ),
        const SizedBox(height: 8),
        if (_isWorking) const Text("Waiting for you to enable service in Settings...", style: TextStyle(fontSize: 12))
      ]),
    );
  }
}
