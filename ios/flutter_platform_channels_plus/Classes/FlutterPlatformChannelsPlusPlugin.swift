import Flutter
import Foundation
import UIKit

/// Flutter Platform Channels Plus Plugin for iOS
/// This plugin provides enhanced platform channel communication capabilities
public class FlutterPlatformChannelsPlusPlugin: NSObject, FlutterPlugin {
    
    /// Plugin registration method
    public static func register(with registrar: FlutterPluginRegistrar) {
        let methodChannel = FlutterMethodChannel(
            name: "flutter_platform_channels_plus/methods",
            binaryMessenger: registrar.messenger()
        )
        
        let instance = FlutterPlatformChannelsPlusPlugin()
        registrar.addMethodCallDelegate(instance, channel: methodChannel)
        
        // Register event channels
        let eventChannel = FlutterEventChannel(
            name: "flutter_platform_channels_plus/events",
            binaryMessenger: registrar.messenger()
        )
        eventChannel.setStreamHandler(instance)
        
        // Register message channels
        let messageChannel = FlutterBasicMessageChannel(
            name: "flutter_platform_channels_plus/messages",
            binaryMessenger: registrar.messenger(),
            codec: FlutterStandardMessageCodec.sharedInstance()
        )
        messageChannel.setMessageHandler(instance)
    }
    
    /// Handle method calls from Flutter
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        // Handle the new payload structure: {method, channel, arguments}
        let payload = call.arguments as? [String: Any]
        let method = payload?["method"] as? String ?? call.method
        let channelName = payload?["channel"] as? String ?? "unknown"
        let arguments = payload?["arguments"]
        
        switch method {
        case "invoke":
            // Handle invoke with nested method
            let actualMethod = payload?["method"] as? String ?? "getPlatformInfo"
            handleInvoke(method: actualMethod, channel: channelName, arguments: arguments, result: result)
            
        case "sendEvent":
            // Handle event sending
            let event = payload?["event"]
            result(["status": "sent", "channel": channelName, "event": event ?? NSNull()])
            
        case "getPlatformInfo":
            result(getPlatformInfo())
            
        case "getData":
            result(getData(arguments: arguments as? [String: Any]))
            
        case "performAction":
            result(performAction(arguments: arguments as? [String: Any]))
            
        case "getIOSCapabilities":
            result(getIOSCapabilities())
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    /// Handle invoke method calls
    private func handleInvoke(method: String, channel: String, arguments: Any?, result: @escaping FlutterResult) {
        switch method {
        case "getPlatformInfo":
            result(getPlatformInfo())
            
        case "getData":
            result(getData(arguments: arguments as? [String: Any]))
            
        case "performAction":
            result(performAction(arguments: arguments as? [String: Any]))
            
        default:
            result(getData(arguments: ["method": method, "channel": channel, "arguments": arguments ?? NSNull()]))
        }
    }
    
    /// Get platform information
    private func getPlatformInfo() -> [String: Any] {
        let device = UIDevice.current
        let systemVersion = UIDevice.current.systemVersion
        
        return [
            "platform": "iOS",
            "version": systemVersion,
            "capabilities": [
                "method_channel",
                "event_channel",
                "message_channel",
                "native_code",
                "swift_package_manager",
                "ui_kit",
                "core_data"
            ],
            "device": device.model,
            "systemName": device.systemName,
            "systemVersion": systemVersion,
            "identifierForVendor": device.identifierForVendor?.uuidString ?? "unknown"
        ]
    }
    
    /// Get data based on arguments
    private func getData(arguments: [String: Any]?) -> [String: Any] {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        
        return [
            "data": arguments?["data"] ?? "ios_default_data",
            "timestamp": timestamp,
            "platform": "iOS",
            "source": "native_swift"
        ]
    }
    
    /// Perform actions based on arguments
    private func performAction(arguments: [String: Any]?) -> [String: Any] {
        let action = arguments?["action"] as? String ?? "unknown"
        
        return [
            "action": action,
            "status": "success",
            "result": "action_completed_on_ios",
            "platform": "iOS",
            "timestamp": ISO8601DateFormatter().string(from: Date())
        ]
    }
    
    /// Get iOS-specific capabilities
    private func getIOSCapabilities() -> [String: Any] {
        return [
            "swift_package_manager": true,
            "native_swift": true,
            "ui_kit": true,
            "core_data": true,
            "core_animation": true,
            "swift_ui": true,
            "metal": true,
            "arkit": true
        ]
    }
}

// MARK: - FlutterStreamHandler
extension FlutterPlatformChannelsPlusPlugin: FlutterStreamHandler {
    
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        // Handle payload structure: {channel, arguments}
        var channelName = "default"
        var eventArguments: Any? = arguments
        
        if let payload = arguments as? [String: Any] {
            channelName = payload["channel"] as? String ?? "default"
            eventArguments = payload["arguments"]
        }
        
        // Start sending periodic events
        var timer: Timer?
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            let event = self.generateEvent(channel: channelName, arguments: eventArguments)
            events(event)
        }
        
        // Store timer to cancel later
        eventTimers[channelName] = timer
        
        return nil
    }
    
    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        // Cancel timer for this channel
        if let payload = arguments as? [String: Any],
           let channelName = payload["channel"] as? String {
            eventTimers[channelName]?.invalidate()
            eventTimers.removeValue(forKey: channelName)
        }
        return nil
    }
    
    private var eventTimers: [String: Timer] = [:]
    
    private func generateEvent(channel: String, arguments: Any?) -> [String: Any] {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        let device = UIDevice.current
        
        return [
            "type": "ios_event",
            "timestamp": timestamp,
            "data": [
                "platform": "iOS",
                "device": device.model,
                "system_version": device.systemVersion,
                "battery_level": device.batteryLevel,
                "battery_state": device.batteryState.rawValue
            ],
            "arguments": arguments
        ]
    }
}

// MARK: - FlutterMessageHandler
extension FlutterPlatformChannelsPlusPlugin: FlutterMessageHandler {
    
    public func handleMessage(_ message: Any?, reply: @escaping FlutterMessageReply) {
        // Handle payload structure: {channel, message}
        var channelName = "default"
        var actualMessage: Any? = message
        
        if let payload = message as? [String: Any] {
            channelName = payload["channel"] as? String ?? "default"
            actualMessage = payload["message"]
        }
        
        if let messageString = actualMessage as? String {
            let response = handleMessageString(message: messageString, channel: channelName)
            reply(["channel": channelName, "message": response])
        } else {
            reply(["channel": channelName, "message": "Message received on iOS"])
        }
    }
    
    private func handleMessageString(message: String, channel: String) -> String {
        switch message {
        case let msg where msg.contains("hello"):
            return "Hello from iOS Swift!"
        case let msg where msg.contains("ping"):
            return "ios_pong"
        case let msg where msg.contains("ios_info"):
            return "iOS Platform Information"
        default:
            return "Message received on iOS: \(message)"
        }
    }
}
