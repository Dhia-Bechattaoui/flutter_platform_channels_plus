// Web platform implementation for flutter_platform_channels_plus
// This file provides WASM-compatible implementations for web platform
// This file should only be imported on web platforms

import 'dart:async' show StreamController, Timer, unawaited;
// ignore_for_file: avoid_web_libraries_in_flutter // Uses dart:html for browser APIs.
// ignore_for_file: deprecated_member_use // dart:js is needed for WebAssembly checks.
import 'dart:html' as html;
import 'dart:js' as js;

import 'package:flutter/foundation.dart';

import 'types.dart';

/// Web-specific message codec for WASM compatibility
class WebMessageCodec {
  const WebMessageCodec();

  /// Encodes a message for web transmission
  dynamic encodeMessage(final Object? message) =>
      // Web-specific encoding (could use JSON.stringify for simple cases)
      // For WASM compatibility, we'll return the message as-is for now
      message;

  /// Decodes a message from web transmission
  dynamic decodeMessage(final Object? message) =>
      // Web-specific decoding
      // For WASM compatibility, we'll return the message as-is for now
      message;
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
    final Duration? timeout,
    final int? retryCount,
    final bool? enableLogging,
    final bool? wasmEnabled,
    final bool? webAssemblySupport,
  }) => WebChannelConfig(
    timeout: timeout ?? this.timeout,
    retryCount: retryCount ?? this.retryCount,
    enableLogging: enableLogging ?? this.enableLogging,
    wasmEnabled: wasmEnabled ?? this.wasmEnabled,
    webAssemblySupport: webAssemblySupport ?? this.webAssemblySupport,
  );

  @override
  String toString() =>
      'WebChannelConfig(timeout: $timeout, retryCount: $retryCount, '
      'enableLogging: $enableLogging, wasmEnabled: $wasmEnabled, '
      'webAssemblySupport: $webAssemblySupport)';
}

/// Web-specific utility functions for WASM compatibility
class WebPlatformUtils {
  const WebPlatformUtils._();
  static const WebPlatformUtils instance = WebPlatformUtils._();

  /// Checks if the current environment supports WASM
  bool get supportsWasm {
    if (kIsWeb) {
      try {
        // Check for WebAssembly support using JavaScript interop
        // js.context is available in dart:js but not in the stub.
        final wasmSupported = js.context.hasProperty('WebAssembly');
        return wasmSupported;
      } on Exception {
        return false;
      }
    }
    return false;
  }

  /// Checks if the current environment supports WebGL
  bool get supportsWebGL {
    if (kIsWeb) {
      try {
        final canvas = html.CanvasElement();
        final gl = canvas.getContext3d();
        return gl != null;
      } on Exception {
        return false;
      }
    }
    return false;
  }

  /// Gets web-specific platform information
  Map<String, dynamic> getWebPlatformInfo() {
    if (!kIsWeb) {
      return {
        'platform': 'web',
        'wasm_supported': false,
        'webgl_supported': false,
        'user_agent': 'Unknown',
        'language': 'en-US',
        'online': true,
        'capabilities': ['method_channel', 'event_channel', 'message_channel'],
      };
    }

    // Use conditional access - will use stubs on non-web platforms
    final userAgent = html.window.navigator.userAgent;
    final language = html.window.navigator.language;
    final online = html.window.navigator.onLine;

    final capabilities = <String>[
      'method_channel',
      'event_channel',
      'message_channel',
    ];
    if (supportsWasm) {
      capabilities.add('wasm');
    }
    if (supportsWebGL) {
      capabilities.add('webgl');
    }
    if (html.window.navigator.serviceWorker != null) {
      capabilities.add('service_worker');
    }

    return {
      'platform': 'web',
      'wasm_supported': supportsWasm,
      'webgl_supported': supportsWebGL,
      'user_agent': userAgent,
      'language': language,
      'online': online,
      'capabilities': capabilities,
      'screen_width': html.window.screen?.width,
      'screen_height': html.window.screen?.height,
    };
  }

  /// Creates a web-optimized channel configuration
  WebChannelConfig createWebConfig({
    final Duration? timeout,
    final int? retryCount,
    final bool? enableLogging,
  }) => WebChannelConfig(
    timeout: timeout ?? const Duration(seconds: 15),
    retryCount: retryCount ?? 2,
    enableLogging: enableLogging ?? false,
    wasmEnabled: supportsWasm,
    webAssemblySupport: supportsWasm,
  );

  /// Simulates web-specific method invocation
  Future<dynamic> simulateWebMethodCall(
    final String method,
    final Object? arguments,
  ) async {
    // Simulate web-specific processing
    await Future<void>.delayed(const Duration(milliseconds: 20));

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
  Stream<dynamic> createWebEventStream(
    final String channelName,
    final Object? arguments,
  ) {
    final controller = StreamController<dynamic>.broadcast();

    Timer.periodic(const Duration(seconds: 1), (final timer) {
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
        unawaited(controller.close());
      }
    });

    return controller.stream;
  }

  dynamic _generateWebEvent(final String channelName, final Object? arguments) {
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
  const WebChannelFactory._();
  static const WebChannelFactory instance = WebChannelFactory._();

  /// Creates a web-optimized method channel configuration
  static WebChannelConfig createMethodChannelConfig({
    final Duration? timeout,
    final int? retryCount,
    final bool? enableLogging,
  }) => WebPlatformUtils.instance.createWebConfig(
    timeout: timeout,
    retryCount: retryCount,
    enableLogging: enableLogging,
  );

  /// Creates a web-optimized event channel configuration
  static WebChannelConfig createEventChannelConfig({
    final Duration? timeout,
    final int? retryCount,
    final bool? enableLogging,
  }) => WebPlatformUtils.instance.createWebConfig(
    timeout: timeout ?? const Duration(seconds: 10),
    retryCount: retryCount ?? 1,
    enableLogging: enableLogging,
  );

  /// Creates a web-optimized message channel configuration
  static WebChannelConfig createMessageChannelConfig({
    final Duration? timeout,
    final int? retryCount,
    final bool? enableLogging,
  }) => WebPlatformUtils.instance.createWebConfig(
    timeout: timeout ?? const Duration(seconds: 20),
    retryCount: retryCount ?? 2,
    enableLogging: enableLogging,
  );

  /// Gets web-specific platform capabilities
  static Map<String, dynamic> getWebCapabilities() =>
      WebPlatformUtils.instance.getWebPlatformInfo();

  /// Checks if a specific web capability is available
  static bool hasWebCapability(final String capability) {
    final capabilities =
        WebPlatformUtils.instance.getWebPlatformInfo()['capabilities'] as List;
    return capabilities.contains(capability);
  }
}
