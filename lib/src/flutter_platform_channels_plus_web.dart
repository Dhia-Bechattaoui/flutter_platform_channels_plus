// Web platform implementation for flutter_platform_channels_plus
// This file provides WASM-compatible implementations for web platform

import 'dart:async';
import 'types.dart';

/// Web-specific message codec for WASM compatibility
class WebMessageCodec {
  const WebMessageCodec();

  /// Encodes a message for web transmission
  dynamic encodeMessage(dynamic message) {
    // Web-specific encoding (could use JSON.stringify for simple cases)
    // For WASM compatibility, we'll return the message as-is for now
    return message;
  }

  /// Decodes a message from web transmission
  dynamic decodeMessage(dynamic message) {
    // Web-specific decoding
    // For WASM compatibility, we'll return the message as-is for now
    return message;
  }
}

/// Web-specific configuration for WASM compatibility
class WebChannelConfig extends ChannelConfig {
  const WebChannelConfig({
    super.timeout,
    super.retryCount,
    super.enableLogging,
    this.wasmEnabled = true,
    this.webAssemblySupport = true,
  });

  /// Whether WASM is enabled for this channel
  final bool wasmEnabled;

  /// Whether WebAssembly is supported
  final bool webAssemblySupport;

  @override
  WebChannelConfig copyWith({
    Duration? timeout,
    int? retryCount,
    bool? enableLogging,
    bool? wasmEnabled,
    bool? webAssemblySupport,
  }) {
    return WebChannelConfig(
      timeout: timeout ?? this.timeout,
      retryCount: retryCount ?? this.retryCount,
      enableLogging: enableLogging ?? this.enableLogging,
      wasmEnabled: wasmEnabled ?? this.wasmEnabled,
      webAssemblySupport: webAssemblySupport ?? this.webAssemblySupport,
    );
  }

  @override
  String toString() {
    return 'WebChannelConfig(timeout: $timeout, retryCount: $retryCount, enableLogging: $enableLogging, wasmEnabled: $wasmEnabled, webAssemblySupport: $webAssemblySupport)';
  }
}

/// Web-specific utility functions for WASM compatibility
class WebPlatformUtils {
  /// Checks if the current environment supports WASM
  static bool get supportsWasm {
    // In a real web environment, this would check for WebAssembly support
    // For now, we'll return true to simulate WASM support
    return true;
  }

  /// Checks if the current environment supports WebGL
  static bool get supportsWebGL {
    // In a real web environment, this would check for WebGL support
    // For now, we'll return true to simulate WebGL support
    return true;
  }

  /// Gets web-specific platform information
  static Map<String, dynamic> getWebPlatformInfo() {
    return {
      'platform': 'web',
      'wasm_supported': supportsWasm,
      'webgl_supported': supportsWebGL,
      'user_agent': 'Web Platform (Simulated)',
      'language': 'en-US',
      'capabilities': ['method_channel', 'event_channel', 'wasm', 'webgl'],
    };
  }

  /// Creates a web-optimized channel configuration
  static WebChannelConfig createWebConfig({
    Duration? timeout,
    int? retryCount,
    bool? enableLogging,
  }) {
    return WebChannelConfig(
      timeout: timeout ?? const Duration(seconds: 15),
      retryCount: retryCount ?? 2,
      enableLogging: enableLogging ?? false,
      wasmEnabled: supportsWasm,
      webAssemblySupport: supportsWasm,
    );
  }

  /// Simulates web-specific method invocation
  static Future<dynamic> simulateWebMethodCall(
    String method,
    dynamic arguments,
  ) async {
    // Simulate web-specific processing
    await Future.delayed(const Duration(milliseconds: 20));

    switch (method) {
      case 'getWebCapabilities':
        return {
          'wasm': supportsWasm,
          'webgl': supportsWebGL,
          'service_worker': true,
          'push_manager': true,
        };
      case 'getWebPlatformInfo':
        return getWebPlatformInfo();
      case 'getData':
        return {
          'data': arguments ?? 'web_default_data',
          'timestamp': DateTime.now().toIso8601String(),
          'platform': 'web',
          'wasm_enabled': supportsWasm,
        };
      default:
        return {
          'method': method,
          'arguments': arguments,
          'status': 'web_handled',
          'platform': 'web',
          'wasm_support': supportsWasm,
        };
    }
  }

  /// Simulates web-specific event generation
  static Stream<dynamic> createWebEventStream(
    String channelName,
    dynamic arguments,
  ) {
    final controller = StreamController<dynamic>.broadcast();

    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (controller.isClosed) {
        timer.cancel();
        return;
      }

      final event = _generateWebEvent(channelName, arguments);
      controller.add(event);
    });

    // Simulate completion after some time
    Timer(const Duration(seconds: 15), () {
      if (!controller.isClosed) {
        controller.close();
      }
    });

    return controller.stream;
  }

  static dynamic _generateWebEvent(String channelName, dynamic arguments) {
    final timestamp = DateTime.now().toIso8601String();

    switch (channelName) {
      case 'web_events':
        return {
          'type': 'web_event',
          'timestamp': timestamp,
          'data': {
            'url': 'https://example.com',
            'user_agent': 'Web Platform (Simulated)',
            'online': true,
            'wasm_enabled': supportsWasm,
          },
          'arguments': arguments,
        };
      case 'performance_metrics':
        return {
          'type': 'performance_update',
          'timestamp': timestamp,
          'data': {
            'memory_usage': 1024 * 1024, // 1MB
            'wasm_memory': supportsWasm ? 512 * 1024 : 0, // 512KB if WASM
            'platform': 'web',
          },
          'arguments': arguments,
        };
      default:
        return {
          'type': 'generic_web_event',
          'timestamp': timestamp,
          'channel': channelName,
          'arguments': arguments,
          'platform': 'web',
          'wasm_support': supportsWasm,
        };
    }
  }
}

/// Web-specific factory for creating optimized channels
class WebChannelFactory {
  /// Creates a web-optimized method channel configuration
  static WebChannelConfig createMethodChannelConfig({
    Duration? timeout,
    int? retryCount,
    bool? enableLogging,
  }) {
    return WebPlatformUtils.createWebConfig(
      timeout: timeout,
      retryCount: retryCount,
      enableLogging: enableLogging,
    );
  }

  /// Creates a web-optimized event channel configuration
  static WebChannelConfig createEventChannelConfig({
    Duration? timeout,
    int? retryCount,
    bool? enableLogging,
  }) {
    return WebPlatformUtils.createWebConfig(
      timeout: timeout ?? const Duration(seconds: 10),
      retryCount: retryCount ?? 1,
      enableLogging: enableLogging,
    );
  }

  /// Creates a web-optimized message channel configuration
  static WebChannelConfig createMessageChannelConfig({
    Duration? timeout,
    int? retryCount,
    bool? enableLogging,
  }) {
    return WebPlatformUtils.createWebConfig(
      timeout: timeout ?? const Duration(seconds: 20),
      retryCount: retryCount ?? 2,
      enableLogging: enableLogging,
    );
  }

  /// Gets web-specific platform capabilities
  static Map<String, dynamic> getWebCapabilities() {
    return WebPlatformUtils.getWebPlatformInfo();
  }

  /// Checks if a specific web capability is available
  static bool hasWebCapability(String capability) {
    final capabilities =
        WebPlatformUtils.getWebPlatformInfo()['capabilities'] as List;
    return capabilities.contains(capability);
  }
}
