/// flutter_platform_channels_plus
///
/// A Flutter plugin that provides simplified platform channel communication
/// with support for all 6 platforms (iOS, Android, Web, Windows, macOS, Linux)
/// and WASM compatibility.
///
/// This library exports all the necessary classes and utilities for working
/// with platform channels in a cross-platform manner.
library;

export 'src/basic_message_channel_plus.dart';
export 'src/event_channel_plus.dart';
export 'src/exceptions.dart';
// Conditionally export web implementation - real file on web, stub on other
// platforms
export 'src/flutter_platform_channels_plus_web_stub_export.dart'
    if (dart.library.html) 'src/flutter_platform_channels_plus_web.dart';

/// ## Features
///
/// - **Method Channels**: Simple method invocation between Flutter and native
///   code
/// - **Event Channels**: Real-time communication with native platforms
/// - **Basic Message Channels**: Raw message passing
/// - **Platform Detection**: Runtime platform identification
/// - **Error Handling**: Comprehensive error management
/// - **Type Safety**: Full null safety support
///
/// ## Usage
///
/// ```dart
/// import 'package:flutter_platform_channels_plus/flutter_platform_channels_plus.dart';
///
/// // Create a method channel
/// final channel = MethodChannelPlus('my_channel');
///
/// // Invoke a method
/// final result = await channel.invokeMethod('getData');
///
/// // Listen to events
/// final eventChannel = EventChannelPlus('my_events');
/// eventChannel.receiveBroadcastStream().listen((event) {
///   print('Received event: $event');
/// });
/// ```
///
/// ## Platform Support
///
/// This plugin supports all major Flutter platforms:
/// - ✅ iOS (Swift/Objective-C)
/// - ✅ Android (Kotlin/Java)
/// - ✅ Web (Dart with WASM)
/// - ✅ Windows (C++)
/// - ✅ macOS (Swift)
/// - ✅ Linux (C++)
///
/// ## Getting Started
///
/// Add this dependency to your `pubspec.yaml`:
///
/// ```yaml
/// dependencies:
///   flutter_platform_channels_plus: ^0.0.1
/// ```
///
/// For more information, visit the [homepage](https://github.com/Dhia-Bechattaoui/flutter_platform_channels_plus).

export 'src/method_channel_plus.dart';
export 'src/platform_detector.dart';
export 'src/types.dart';
