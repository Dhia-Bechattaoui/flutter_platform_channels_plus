# flutter_platform_channels_plus

[![Pub Version](https://img.shields.io/pub/v/flutter_platform_channels_plus)](https://pub.dev/packages/flutter_platform_channels_plus)
[![Flutter Version](https://img.shields.io/badge/flutter-%3E%3D3.32.0-blue.svg)](https://flutter.dev/)
[![Dart Version](https://img.shields.io/badge/dart-%3E%3D3.8.0-blue.svg)](https://dart.dev/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

A Flutter plugin that provides simplified platform channel communication with support for all 6 platforms (iOS, Android, Web, Windows, macOS, Linux) and WASM compatibility.

<img src="assets/example.gif" width="300" alt="Example Demo">

## ✨ Features

- **🔄 Method Channels**: Simple method invocation between Flutter and native code
- **📡 Event Channels**: Real-time communication with native platforms
- **💬 Basic Message Channels**: Raw message passing with custom codecs
- **🔍 Platform Detection**: Runtime platform identification and capability checking
- **⚡ Error Handling**: Comprehensive error management with custom exceptions
- **🛡️ Type Safety**: Full null safety support and generic type handling
- **⚙️ Configuration**: Flexible configuration options for timeouts, retries, and logging
- **🌐 WASM Support**: WebAssembly compatibility for web platform

## 🚀 Supported Platforms

| Platform | Support | Native Code | WASM |
|----------|---------|-------------|------|
| **iOS** | ✅ Full | ✅ Yes | ❌ No |
| **Android** | ✅ Full | ✅ Yes | ❌ No |
| **Web** | ✅ Full | ❌ No | ✅ Yes |
| **Windows** | ✅ Full | ✅ Yes | ❌ No |
| **macOS** | ✅ Full | ✅ Yes | ❌ No |
| **Linux** | ✅ Full | ✅ Yes | ❌ No |

## 📦 Installation

Add this dependency to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_platform_channels_plus: ^0.1.0
```

Then run:

```bash
flutter pub get
```

## 🎯 Quick Start

### Basic Usage

```dart
import 'package:flutter_platform_channels_plus/flutter_platform_channels_plus.dart';

// Create a method channel
final channel = MethodChannelPlus('my_channel');

// Invoke a method
final result = await channel.invokeMethod('getData');
if (result.isSuccess) {
  print('Data: ${result.data}');
} else {
  print('Error: ${result.error}');
}
```

### Event Channels

```dart
// Create an event channel
final eventChannel = EventChannelPlus('sensor_data');

// Listen to events
eventChannel.receiveBroadcastStream().listen((event) {
  print('Received sensor data: $event');
});
```

### Message Channels

```dart
// Create a message channel for text
final messageChannel = BasicMessageChannelPlus.forText('chat');

// Send a message
await messageChannel.send('Hello, World!');

// Send and receive
final response = await messageChannel.sendAndReceive('ping');
print('Response: $response'); // Output: pong
```

## 🔧 Configuration

### Channel Configuration

```dart
final config = ChannelConfig(
  timeout: Duration(seconds: 30),
  retryCount: 3,
  enableLogging: true,
);

final channel = MethodChannelPlus('my_channel', config: config);
```

### Pre-configured Channels

```dart
// High-frequency events (optimized for performance)
final sensorChannel = EventChannelPlus.forHighFrequency('sensors');

// Debug mode (with logging and longer timeouts)
final debugChannel = EventChannelPlus.forDebug('debug');

// Text-based communication
final textChannel = BasicMessageChannelPlus.forText('messages');

// Binary data communication
final binaryChannel = BasicMessageChannelPlus.forBinary('files');
```

## 📚 API Reference

### MethodChannelPlus

The enhanced method channel with better error handling and configuration.

```dart
class MethodChannelPlus {
  // Basic method invocation
  Future<ChannelResult<dynamic>> invokeMethod(String method, [dynamic arguments]);
  
  // Strict method invocation (throws on error)
  Future<T> invokeMethodStrict<T>(String method, [dynamic arguments]);
  
  // Method invocation with retry logic
  Future<ChannelResult<dynamic>> invokeMethodWithRetry(String method, [dynamic arguments, int? maxRetries]);
  
  // Method invocation with timeout
  Future<ChannelResult<dynamic>> invokeMethodWithTimeout(String method, [dynamic arguments, Duration? timeout]);
}
```

### EventChannelPlus

Real-time communication channel for events and streams.

```dart
class EventChannelPlus {
  // Broadcast stream (multiple listeners)
  Stream<dynamic> receiveBroadcastStream([dynamic arguments]);
  
  // Single subscription stream
  Stream<dynamic> receiveStream([dynamic arguments]);
  
  // Send event to platform
  Future<ChannelResult<void>> sendEvent(dynamic event);
}
```

### BasicMessageChannelPlus

Raw message passing with custom codecs.

```dart
class BasicMessageChannelPlus<T> {
  // Send message
  Future<ChannelResult<void>> send(T message);
  
  // Send and receive
  Future<ChannelResult<T>> sendAndReceive(T message);
  
  // Set message handler
  Future<ChannelResult<void>> setMessageHandler(Future<T?> Function(T? message)? handler);
}
```

### Platform Detection

```dart
class PlatformDetector {
  // Current platform
  static PlatformType get currentPlatform;
  
  // Platform capabilities
  static bool get isWeb;
  static bool get isMobile;
  static bool get isDesktop;
  static bool get supportsNativeCode;
  static bool get supportsWasm;
  
  // Check specific capability
  static bool supportsCapability(String capability);
}
```

## 🧪 Testing

Run the test suite:

```bash
flutter test
```

Run with coverage:

```bash
flutter test --coverage
```

## 📖 Examples

Check out the `example/` directory for complete usage examples:

- **Basic Example**: Simple method channel usage
- **Event Example**: Real-time event handling
- **Message Example**: Custom message codecs
- **Platform Example**: Platform detection and capabilities

## 🔍 Platform Analysis

This plugin has been analyzed with:

- ✅ **Pana**: Full score analysis
- ✅ **Flutter Analyze**: Code quality checks
- ✅ **Dart Analysis**: Language compliance
- ✅ **Dry Publish**: Pre-publication validation

**Target Score: 160/160** 🎯

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Development Setup

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Flutter team for the excellent platform channel architecture
- The Dart community for continuous improvements
- Contributors and users of this plugin

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/Dhia-Bechattaoui/flutter_platform_channels_plus/issues)
- **Discussions**: [GitHub Discussions](https://github.com/Dhia-Bechattaoui/flutter_platform_channels_plus/discussions)
- **Email**: [Contact Developer](mailto:contact@example.com)

---

**Made with ❤️ by [Dhia Bechattaoui](https://github.com/Dhia-Bechattaoui)**
