package com.example.great_malaysia_ai_hackathon

import android.accessibilityservice.AccessibilityService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.text.TextUtils
import android.util.Log
import android.view.accessibility.AccessibilityManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val TAG = "MainActivity"
        private const val METHOD_CHANNEL = "gmh/fake_news_detection"
        private const val EVENT_CHANNEL = "gmh/fake_news_detection_stream"
        private const val ACCESSIBILITY_CHANNEL = "accessibility_channel"
        private const val PREFS_NAME = "gmh_prefs"
        private const val KEY_DETECTION_ENABLED = "detection_enabled"

        @Volatile
        private var eventSink: EventChannel.EventSink? = null

        fun emitFakeNewsDetectionText(text: String) {
            if (FakeNewsDetectionManager.isDetectionEnabled) {
                Log.i(TAG, "emitFakeNewsDetectionText -> sending ${text.length} chars")
                eventSink?.success(text)
            } else {
                Log.i(TAG, "emitFakeNewsDetectionText -> detection disabled; not sending")
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // method channel for detection toggle and queries
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setDetectionEnabled" -> {
						val enabled = call.argument<Boolean>("enabled") ?: false
						FakeNewsDetectionManager.isDetectionEnabled = enabled
						saveDetectionState(enabled)   // ✅ persist it
						result.success(true)
					}
					"isDetectionEnabled" -> {
						result.success(loadDetectionState())   // ✅ read persisted value
					}
                    "sendTestEvent" -> {
                        // Send a small test string to the Flutter event stream.
                        val test = "TEST_EVENT_FROM_NATIVE: ${System.currentTimeMillis()}"
                        Log.i(TAG, "sendTestEvent -> $test")
                        eventSink?.success(test)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        // accessibility channel (open settings, check status)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ACCESSIBILITY_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openAccessibilitySettings" -> {
                        try {
                            val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            Log.e(TAG, "openAccessibilitySettings error", e)
                            result.error("OPEN_FAIL", e.message, null)
                        }
                    }
                    "isAccessibilityEnabled" -> {
                        val enabled = isAccessibilityServiceEnabled(FakeNewsDetectionService::class.java)
                        Log.i(TAG, "isAccessibilityEnabled -> $enabled")
                        result.success(enabled)
                    }
                    else -> result.notImplemented()
                }
            }

        // event channel to send captured text to Flutter
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    Log.i(TAG, "EventChannel onListen")
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    Log.i(TAG, "EventChannel onCancel")
                    eventSink = null
                }
            })
    }

    private fun isAccessibilityServiceEnabled(serviceClass: Class<out AccessibilityService>): Boolean {
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false

        val expectedName = ComponentName(packageName, serviceClass.name).flattenToString()
        val colonSplitter = TextUtils.SimpleStringSplitter(':')
        colonSplitter.setString(enabledServices)
        while (colonSplitter.hasNext()) {
            val componentName = colonSplitter.next()
            if (componentName.equals(expectedName, ignoreCase = true)) {
                return true
            }
        }
        return false
    }

    private fun saveDetectionState(enabled: Boolean) {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putBoolean(KEY_DETECTION_ENABLED, enabled).apply()
    }

    private fun loadDetectionState(): Boolean {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getBoolean(KEY_DETECTION_ENABLED, false)
    }
}
