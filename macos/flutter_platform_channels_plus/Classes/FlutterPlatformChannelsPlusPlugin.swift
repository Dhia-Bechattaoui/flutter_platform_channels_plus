import Flutter
import Foundation

/// Flutter Platform Channels Plus Plugin for macOS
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
            
        case "getMacOSCapabilities":
            result(getMacOSCapabilities())
            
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
        return [
            "platform": "macOS",
            "version": ProcessInfo.processInfo.operatingSystemVersionString,
            "capabilities": [
                "method_channel",
                "event_channel",
                "message_channel",
                "native_code",
                "swift_package_manager"
            ],
            "architecture": ProcessInfo.processInfo.machineHardwareName,
            "processorCount": ProcessInfo.processInfo.processorCount
        ]
    }
    
    /// Get data based on arguments
    private func getData(arguments: [String: Any]?) -> [String: Any] {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        
        return [
            "data": arguments?["data"] ?? "macos_default_data",
            "timestamp": timestamp,
            "platform": "macOS",
            "source": "native_swift"
        ]
    }
    
    /// Perform actions based on arguments
    private func performAction(arguments: [String: Any]?) -> [String: Any] {
        let action = arguments?["action"] as? String ?? "unknown"
        
        return [
            "action": action,
            "status": "success",
            "result": "action_completed_on_macos",
            "platform": "macOS",
            "timestamp": ISO8601DateFormatter().string(from: Date())
        ]
    }
    
    /// Get macOS-specific capabilities
    private func getMacOSCapabilities() -> [String: Any] {
        return [
            "swift_package_manager": true,
            "native_swift": true,
            "cocoa_framework": true,
            "metal_support": true,
            "core_animation": true,
            "swift_ui": true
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
        
        return [
            "type": "macos_event",
            "timestamp": timestamp,
            "data": [
                "platform": "macOS",
                "memory_usage": ProcessInfo.processInfo.physicalMemory,
                "processor_count": ProcessInfo.processInfo.processorCount,
                "system_uptime": ProcessInfo.processInfo.systemUptime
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
            reply(["channel": channelName, "message": "Message received on macOS"])
        }
    }
    
    private func handleMessageString(message: String, channel: String) -> String {
        switch message {
        case let msg where msg.contains("hello"):
            return "Hello from macOS Swift!"
        case let msg where msg.contains("ping"):
            return "macos_pong"
        case let msg where msg.contains("macos_info"):
            return "macOS Platform Information"
        default:
            return "Message received on macOS: \(message)"
        }
    }
}
