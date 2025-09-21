import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../main.dart'; // ensure flutterLocalNotificationsPlugin is defined here

class FakeNewsDetectionController {
  static const _methodChannel = MethodChannel('gmh/fake_news_detection');
  static const _eventChannel = EventChannel('gmh/fake_news_detection_stream');
  static const _accessChannel = MethodChannel('accessibility_channel');

  static StreamSubscription? _subscription;

  // ⏳ throttle state
  static DateTime? _lastRequestTime;
  static String? _lastHash;

  /// Enable or disable detection (also attaches/detaches listener)
  static Future<void> enableDetection(bool enabled) async {
    await _methodChannel.invokeMethod("setDetectionEnabled", {"enabled": enabled});
    if (enabled) {
      if (_subscription == null) {
        _subscription = _eventChannel.receiveBroadcastStream().listen(
          _onTextCaptured,
          onError: (err) => print("Event channel error: $err"),
          cancelOnError: false,
        );
        print("[Controller] subscription started");
      }
    } else {
      await _subscription?.cancel();
      _subscription = null;
      print("[Controller] subscription cancelled");
    }
  }

  /// Ask native if detection flag is enabled
  static Future<bool> isDetectionEnabled() async {
    try {
      final result = await _methodChannel.invokeMethod("isDetectionEnabled");
      return result == true;
    } catch (e) {
      print("isDetectionEnabled error: $e");
      return false;
    }
  }

  /// Check if accessibility service itself is running
  static Future<bool> isAccessibilityEnabled() async {
    try {
      final result = await _accessChannel.invokeMethod("isAccessibilityEnabled");
      return result == true;
    } catch (e) {
      print("isAccessibilityEnabled error: $e");
      return false;
    }
  }

  /// Open accessibility settings
  static Future<void> openAccessibilitySettings() async {
    try {
      await _accessChannel.invokeMethod("openAccessibilitySettings");
    } catch (e) {
      print("openAccessibilitySettings error: $e");
    }
  }

  /// Ask native to push a fake event (debugging)
  static Future<void> sendNativeTestEvent() async {
    try {
      await _methodChannel.invokeMethod("sendTestEvent");
    } catch (e) {
      print("sendNativeTestEvent error: $e");
    }
  }

  /// Handle captured text stream
  static Future<void> _onTextCaptured(dynamic text) async {
    if (text is! String || text.trim().isEmpty) return;

    final now = DateTime.now();
    final hash = text.hashCode.toString();

    // Skip duplicate text
    if (_lastHash == hash) return;

    // Skip if called too fast (< 5s interval)
    if (_lastRequestTime != null &&
        now.difference(_lastRequestTime!).inSeconds < 5) {
      return;
    }

    _lastHash = hash;
    _lastRequestTime = now;

    print("[Controller] onTextCaptured (len=${text.length})");

    try {
      final response = await http.post(
        Uri.parse("https://kp7g1ef4yh.execute-api.us-east-1.amazonaws.com/FakeNewsClassifier/classify"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": text}),
      );

      final result = jsonDecode(response.body);
      print("[Controller] result: $result");
      if (result["prediction"] == "FAKE") {
        await showFakeNewsNotification("🚨 Fake News Detected:\n${text.substring(0, 200)}");
      }
    } catch (e) {
      print("Error detecting fake news: $e");
    }
  }

  /// Push system notification
  static Future<void> showFakeNewsNotification(String text) async {
    const androidDetails = AndroidNotificationDetails(
      'fake_news_channel',
      'Fake News Alerts',
      channelDescription: 'Alerts for suspicious/fake content',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch % 100000, // unique ID
      'Fake News Detection',
      text,
      details,
    );
  }
}
