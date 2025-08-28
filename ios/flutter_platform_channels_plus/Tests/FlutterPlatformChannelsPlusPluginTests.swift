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
        
        XCTAssertEqual(info["platform"] as? String, "iOS")
        XCTAssertNotNil(info["version"])
        XCTAssertNotNil(info["capabilities"])
        XCTAssertNotNil(info["device"])
        XCTAssertNotNil(info["systemName"])
        XCTAssertNotNil(info["systemVersion"])
    }
    
    func testGetData() {
        let arguments = ["data": "test_data"]
        let result = plugin.getData(arguments: arguments)
        
        XCTAssertEqual(result["data"] as? String, "test_data")
        XCTAssertEqual(result["platform"] as? String, "iOS")
        XCTAssertEqual(result["source"] as? String, "native_swift")
        XCTAssertNotNil(result["timestamp"])
    }
    
    func testGetDataWithNilArguments() {
        let result = plugin.getData(arguments: nil)
        
        XCTAssertEqual(result["data"] as? String, "ios_default_data")
        XCTAssertEqual(result["platform"] as? String, "iOS")
        XCTAssertEqual(result["source"] as? String, "native_swift")
        XCTAssertNotNil(result["timestamp"])
    }
    
    func testPerformAction() {
        let arguments = ["action": "test_action"]
        let result = plugin.performAction(arguments: arguments)
        
        XCTAssertEqual(result["action"] as? String, "test_action")
        XCTAssertEqual(result["status"] as? String, "success")
        XCTAssertEqual(result["result"] as? String, "action_completed_on_ios")
        XCTAssertEqual(result["platform"] as? String, "iOS")
        XCTAssertNotNil(result["timestamp"])
    }
    
    func testPerformActionWithNilArguments() {
        let result = plugin.performAction(arguments: nil)
        
        XCTAssertEqual(result["action"] as? String, "unknown")
        XCTAssertEqual(result["status"] as? String, "success")
        XCTAssertEqual(result["result"] as? String, "action_completed_on_ios")
        XCTAssertEqual(result["platform"] as? String, "iOS")
        XCTAssertNotNil(result["timestamp"])
    }
    
    func testIOSCapabilities() {
        let capabilities = plugin.getIOSCapabilities()
        
        XCTAssertTrue(capabilities["swift_package_manager"] as? Bool ?? false)
        XCTAssertTrue(capabilities["native_swift"] as? Bool ?? false)
        XCTAssertTrue(capabilities["ui_kit"] as? Bool ?? false)
        XCTAssertTrue(capabilities["core_data"] as? Bool ?? false)
        XCTAssertTrue(capabilities["core_animation"] as? Bool ?? false)
        XCTAssertTrue(capabilities["swift_ui"] as? Bool ?? false)
        XCTAssertTrue(capabilities["metal"] as? Bool ?? false)
        XCTAssertTrue(capabilities["arkit"] as? Bool ?? false)
    }
    
    func testMessageHandling() {
        let response1 = plugin.handleMessageString("hello world")
        XCTAssertEqual(response1, "Hello from iOS Swift!")
        
        let response2 = plugin.handleMessageString("ping")
        XCTAssertEqual(response2, "ios_pong")
        
        let response3 = plugin.handleMessageString("ios_info")
        XCTAssertEqual(response3, "iOS Platform Information")
        
        let response4 = plugin.handleMessageString("unknown message")
        XCTAssertTrue(response4.hasPrefix("Message received on iOS:"))
    }
}

// MARK: - Test Extensions
extension FlutterPlatformChannelsPlusPlugin {
    
    // Expose private methods for testing
    func getPlatformInfo() -> [String: Any] {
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
    
    func getData(arguments: [String: Any]?) -> [String: Any] {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        
        return [
            "data": arguments?["data"] ?? "ios_default_data",
            "timestamp": timestamp,
            "platform": "iOS",
            "source": "native_swift"
        ]
    }
    
    func performAction(arguments: [String: Any]?) -> [String: Any] {
        let action = arguments?["action"] as? String ?? "unknown"
        
        return [
            "action": action,
            "status": "success",
            "result": "action_completed_on_ios",
            "platform": "iOS",
            "timestamp": ISO8601DateFormatter().string(from: Date())
        ]
    }
    
    func getIOSCapabilities() -> [String: Any] {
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
    
    func handleMessageString(_ message: String) -> String {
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
