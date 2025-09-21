package com.example.great_malaysia_ai_hackathon

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

class FakeNewsDetectionService : AccessibilityService() {
    companion object {
        private const val TAG = "FakeNewsDetectionService"
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        val info = AccessibilityServiceInfo().apply {
            eventTypes = AccessibilityEvent.TYPES_ALL_MASK
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            flags = AccessibilityServiceInfo.FLAG_REPORT_VIEW_IDS or
                    AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS
            packageNames = null
        }
        serviceInfo = info
        Log.i(TAG, "Service connected, serviceInfo set")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        try {
            val typeName = when (event.eventType) {
                AccessibilityEvent.TYPE_VIEW_CLICKED -> "VIEW_CLICKED"
                AccessibilityEvent.TYPE_VIEW_TEXT_CHANGED -> "VIEW_TEXT_CHANGED"
                AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED -> "WINDOW_CONTENT_CHANGED"
                AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED -> "WINDOW_STATE_CHANGED"
                else -> event.eventType.toString()
            }
            Log.d(TAG, "Event: $typeName from package=${event.packageName}")

            // Extract visible text for fake news detection
            rootInActiveWindow?.let { root ->
                val texts = mutableListOf<String>()
                collectTextNodes(root, texts)
                if (texts.isNotEmpty()) {
                    val joined = texts.distinct().joinToString(separator = "\n")
                    Log.d(TAG, "Captured text length=${joined.length}, elements=${texts.size}")
                    // send to Flutter (MainActivity will only forward if detection enabled)
                    MainActivity.emitFakeNewsDetectionText(joined)
                }
            }
        } catch (t: Throwable) {
            Log.e(TAG, "Error in fake news detection", t)
        }
    }

    private fun collectTextNodes(node: AccessibilityNodeInfo, out: MutableList<String>) {
        node.text?.toString()?.takeIf { it.isNotBlank() }?.let { out.add(it) }
        node.contentDescription?.toString()?.takeIf { it.isNotBlank() }?.let { out.add(it) }
        val childCount = node.childCount
        for (i in 0 until childCount) {
            val child = node.getChild(i)
            if (child != null) {
                collectTextNodes(child, out)
                child.recycle() // recycle the child you obtained
            }
        }
    }

    override fun onInterrupt() {
        Log.i(TAG, "Fake News Detection Service interrupted")
    }
}
