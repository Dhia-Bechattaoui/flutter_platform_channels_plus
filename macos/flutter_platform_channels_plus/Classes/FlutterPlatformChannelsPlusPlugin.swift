import Flutter
import Foundation

/// Flutter Platform Channels Plus Plugin for macOS
/// This plugin provides enhanced platform channel communication capabilities
public class FlutterPlatformChannelsPlusPlugin: NSObject, FlutterPlugin {
    
    /// Plugin registration method
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "flutter_platform_channels_plus",
            binaryMessenger: registrar.messenger()
        )
        
        let instance = FlutterPlatformChannelsPlusPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
        
        // Register event channels
        let eventChannel = FlutterEventChannel(
            name: "flutter_platform_channels_plus_events",
            binaryMessenger: registrar.messenger()
        )
        eventChannel.setStreamHandler(instance)
        
        // Register message channels
        let messageChannel = FlutterBasicMessageChannel(
            name: "flutter_platform_channels_plus_messages",
            binaryMessenger: registrar.messenger(),
            codec: FlutterStandardMessageCodec.sharedInstance()
        )
        messageChannel.setMessageHandler(instance)
    }
    
    /// Handle method calls from Flutter
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getPlatformInfo":
            result(getPlatformInfo())
            
        case "getData":
            let arguments = call.arguments as? [String: Any]
            result(getData(arguments: arguments))
            
        case "performAction":
            let arguments = call.arguments as? [String: Any]
            result(performAction(arguments: arguments))
            
        case "getMacOSCapabilities":
            result(getMacOSCapabilities())
            
        default:
            result(FlutterMethodNotImplemented)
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
        // Start sending periodic events
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { timer in
            let event = self.generateEvent(arguments: arguments)
            events(event)
        }
        
        return nil
    }
    
    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        return nil
    }
    
    private func generateEvent(arguments: Any?) -> [String: Any] {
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
        if let messageString = message as? String {
            let response = handleMessageString(messageString)
            reply(response)
        } else {
            reply("Unsupported message type")
        }
    }
    
    private func handleMessageString(_ message: String) -> String {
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
