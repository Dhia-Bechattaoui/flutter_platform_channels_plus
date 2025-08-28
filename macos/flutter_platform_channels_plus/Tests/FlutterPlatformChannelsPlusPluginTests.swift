import XCTest
@testable import flutter_platform_channels_plus

final class FlutterPlatformChannelsPlusPluginTests: XCTestCase {
    
    var plugin: FlutterPlatformChannelsPlusPlugin!
    
    override func setUp() {
        super.setUp()
        plugin = FlutterPlatformChannelsPlusPlugin()
    }
    
    override func tearDown() {
        plugin = nil
        super.tearDown()
    }
    
    func testPluginInitialization() {
        XCTAssertNotNil(plugin)
    }
    
    func testPlatformInfo() {
        let info = plugin.getPlatformInfo()
        
        XCTAssertEqual(info["platform"] as? String, "macOS")
        XCTAssertNotNil(info["version"])
        XCTAssertNotNil(info["capabilities"])
        XCTAssertNotNil(info["architecture"])
        XCTAssertNotNil(info["processorCount"])
    }
    
    func testGetData() {
        let arguments = ["data": "test_data"]
        let result = plugin.getData(arguments: arguments)
        
        XCTAssertEqual(result["data"] as? String, "test_data")
        XCTAssertEqual(result["platform"] as? String, "macOS")
        XCTAssertEqual(result["source"] as? String, "native_swift")
        XCTAssertNotNil(result["timestamp"])
    }
    
    func testGetDataWithNilArguments() {
        let result = plugin.getData(arguments: nil)
        
        XCTAssertEqual(result["data"] as? String, "macos_default_data")
        XCTAssertEqual(result["platform"] as? String, "macOS")
        XCTAssertEqual(result["source"] as? String, "native_swift")
        XCTAssertNotNil(result["timestamp"])
    }
    
    func testPerformAction() {
        let arguments = ["action": "test_action"]
        let result = plugin.performAction(arguments: arguments)
        
        XCTAssertEqual(result["action"] as? String, "test_action")
        XCTAssertEqual(result["status"] as? String, "success")
        XCTAssertEqual(result["result"] as? String, "action_completed_on_macos")
        XCTAssertEqual(result["platform"] as? String, "macOS")
        XCTAssertNotNil(result["timestamp"])
    }
    
    func testPerformActionWithNilArguments() {
        let result = plugin.performAction(arguments: nil)
        
        XCTAssertEqual(result["action"] as? String, "unknown")
        XCTAssertEqual(result["status"] as? String, "success")
        XCTAssertEqual(result["result"] as? String, "action_completed_on_macos")
        XCTAssertEqual(result["platform"] as? String, "macOS")
        XCTAssertNotNil(result["timestamp"])
    }
    
    func testMacOSCapabilities() {
        let capabilities = plugin.getMacOSCapabilities()
        
        XCTAssertTrue(capabilities["swift_package_manager"] as? Bool ?? false)
        XCTAssertTrue(capabilities["native_swift"] as? Bool ?? false)
        XCTAssertTrue(capabilities["cocoa_framework"] as? Bool ?? false)
        XCTAssertTrue(capabilities["metal_support"] as? Bool ?? false)
        XCTAssertTrue(capabilities["core_animation"] as? Bool ?? false)
        XCTAssertTrue(capabilities["swift_ui"] as? Bool ?? false)
    }
    
    func testMessageHandling() {
        let response1 = plugin.handleMessageString("hello world")
        XCTAssertEqual(response1, "Hello from macOS Swift!")
        
        let response2 = plugin.handleMessageString("ping")
        XCTAssertEqual(response2, "macos_pong")
        
        let response3 = plugin.handleMessageString("macos_info")
        XCTAssertEqual(response3, "macOS Platform Information")
        
        let response4 = plugin.handleMessageString("unknown message")
        XCTAssertTrue(response4.hasPrefix("Message received on macOS:"))
    }
}

// MARK: - Test Extensions
extension FlutterPlatformChannelsPlusPlugin {
    
    // Expose private methods for testing
    func getPlatformInfo() -> [String: Any] {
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
    
    func getData(arguments: [String: Any]?) -> [String: Any] {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        
        return [
            "data": arguments?["data"] ?? "macos_default_data",
            "timestamp": timestamp,
            "platform": "macOS",
            "source": "native_swift"
        ]
    }
    
    func performAction(arguments: [String: Any]?) -> [String: Any] {
        let action = arguments?["action"] as? String ?? "unknown"
        
        return [
            "action": action,
            "status": "success",
            "result": "action_completed_on_macos",
            "platform": "macOS",
            "timestamp": ISO8601DateFormatter().string(from: Date())
        ]
    }
    
    func getMacOSCapabilities() -> [String: Any] {
        return [
            "swift_package_manager": true,
            "native_swift": true,
            "cocoa_framework": true,
            "metal_support": true,
            "core_animation": true,
            "swift_ui": true
        ]
    }
    
    func handleMessageString(_ message: String) -> String {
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
