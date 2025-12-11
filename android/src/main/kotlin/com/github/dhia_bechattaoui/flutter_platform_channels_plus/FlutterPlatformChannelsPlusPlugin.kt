package com.github.dhia_bechattaoui.flutter_platform_channels_plus

import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.StandardMessageCodec
import java.util.Timer
import java.util.TimerTask

/** Android entry point for the flutter_platform_channels_plus plugin. */
class FlutterPlatformChannelsPlusPlugin : FlutterPlugin, MethodCallHandler,
    EventChannel.StreamHandler, BasicMessageChannel.MessageHandler<Any> {

    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var messageChannel: BasicMessageChannel<Any>? = null
    private var eventsSink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var eventTimer: Timer? = null

    override fun onAttachedToEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel = MethodChannel(binding.binaryMessenger, METHOD_CHANNEL_NAME)
            .apply { setMethodCallHandler(this@FlutterPlatformChannelsPlusPlugin) }
        eventChannel = EventChannel(binding.binaryMessenger, EVENT_CHANNEL_NAME)
            .apply { setStreamHandler(this@FlutterPlatformChannelsPlusPlugin) }
        messageChannel = BasicMessageChannel(
            binding.binaryMessenger,
            MESSAGE_CHANNEL_NAME,
            StandardMessageCodec.INSTANCE
        ).apply { setMessageHandler(this@FlutterPlatformChannelsPlusPlugin) }
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "invoke" -> handleInvoke(call, result)
            "sendEvent" -> handleSendEvent(call, result)
            "getPlatformVersion" -> {
                val version = "Android ${Build.VERSION.RELEASE}"
                result.success(version)
            }
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        eventChannel?.setStreamHandler(null)
        eventChannel = null
        messageChannel?.setMessageHandler(null)
        messageChannel = null
        stopEvents()
    }

    private fun handleInvoke(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *> ?: run {
            result.error("invalid_args", "Arguments must be a map", null)
            return
        }

        val channelName = args["channel"] as? String ?: "default"
        val method = args["method"] as? String ?: ""
        val arguments = args["arguments"]

        when (method) {
            "getPlatformInfo" -> result.success(
                mapOf(
                    "platform" to "Android",
                    "version" to Build.VERSION.RELEASE,
                    "channel" to channelName
                )
            )
            "getData" -> result.success(
                mapOf(
                    "data" to (arguments ?: "default_data"),
                    "timestamp" to System.currentTimeMillis(),
                    "channel" to channelName
                )
            )
            else -> result.notImplemented()
        }
    }

    private fun handleSendEvent(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *> ?: run {
            result.error("invalid_args", "Arguments must be a map", null)
            return
        }
        val channelName = args["channel"] as? String ?: "default"
        val event = args["event"]
        eventsSink?.success(
            mapOf(
                "channel" to channelName,
                "event" to event,
                "timestamp" to System.currentTimeMillis()
            )
        )
        result.success(null)
    }

    // EventChannel.StreamHandler
    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventsSink = events
        startEvents(arguments)
    }

    override fun onCancel(arguments: Any?) {
        // Gracefully handle cancellation - don't throw if no active stream
        try {
            stopEvents()
        } catch (_: Exception) {
            // Ignore cancellation errors
        }
    }

    private fun startEvents(arguments: Any?) {
        stopEvents()
        eventTimer = Timer()
        eventTimer?.scheduleAtFixedRate(object : TimerTask() {
            override fun run() {
                mainHandler.post {
                    eventsSink?.success(
                        mapOf(
                            "type" to "generic_event",
                            "timestamp" to System.currentTimeMillis(),
                            "arguments" to arguments
                        )
                    )
                }
            }
        }, 0, 2000)
    }

    private fun stopEvents() {
        try {
            eventTimer?.cancel()
            eventTimer = null
            eventsSink = null
        } catch (e: Exception) {
            // Ignore any errors during cleanup
        }
    }

    // BasicMessageChannel.MessageHandler
    override fun onMessage(message: Any?, reply: BasicMessageChannel.Reply<Any>) {
        mainHandler.post {
            try {
                // Handle payload structure: {channel, message}
                var channelName = "default"
                var actualMessage: Any? = message

                if (message is Map<*, *>) {
                    channelName = (message["channel"] as? String) ?: "default"
                    actualMessage = message["message"]
                }

                val response = handleMessage(actualMessage, channelName)

                // Return response in the same format: {channel, message}
                val responseMap = mapOf(
                    "channel" to channelName,
                    "message" to response
                )
                reply.reply(responseMap)
            } catch (e: Exception) {
                reply.reply(mapOf("channel" to "default", "message" to "Error: ${e.message}"))
            }
        }
    }

    private fun handleMessage(message: Any?, channelName: String): String {
        return when {
            message is String && message.contains("hello", ignoreCase = true) -> {
                "Hello from Android Kotlin!"
            }
            message is String && message.contains("ping", ignoreCase = true) -> {
                "android_pong"
            }
            message is String -> {
                "Message received on Android: $message"
            }
            else -> {
                "Message received on Android"
            }
        }
    }

    private companion object {
        const val METHOD_CHANNEL_NAME = "flutter_platform_channels_plus/methods"
        const val EVENT_CHANNEL_NAME = "flutter_platform_channels_plus/events"
        const val MESSAGE_CHANNEL_NAME = "flutter_platform_channels_plus/messages"
    }
}

