// Conditional import for dart:io - only available on native platforms
// On web, use the stub file instead
import 'dart:io' if (dart.library.html) 'platform_io_stub.dart' as io;

import 'package:flutter/foundation.dart';

import 'types.dart';

/// Utility class for detecting the current platform and its capabilities.
/// This implementation uses dart:io for native platforms and is
/// WASM-compatible for web.
class PlatformDetector {
  PlatformDetector._();

  static PlatformType? _currentPlatform;
  static bool? _isWeb;
  static bool? _isMobile;
  static bool? _isDesktop;

  /// Returns the current platform type.
  static PlatformType get currentPlatform {
    _currentPlatform ??= _detectPlatform();
    return _currentPlatform!;
  }

  /// Returns whether the current platform is web.
  static bool get isWeb {
    _isWeb ??= kIsWeb;
    return _isWeb!;
  }

  /// Returns whether the current platform is mobile (iOS or Android).
  static bool get isMobile {
    _isMobile ??= _detectIsMobile();
    return _isMobile!;
  }

  /// Returns whether the current platform is desktop (Windows, macOS, or
  /// Linux).
  static bool get isDesktop {
    _isDesktop ??= _detectIsDesktop();
    return _isDesktop!;
  }

  /// Returns whether the current platform supports native code execution.
  static bool get supportsNativeCode => currentPlatform.supportsNativeCode;

  /// Returns whether the current platform supports WASM.
  static bool get supportsWasm => currentPlatform.supportsWasm;

  /// Returns the platform name as a string.
  static String get platformName => currentPlatform.name;

  /// Returns a detailed description of the current platform.
  static String get platformDescription {
    final platform = currentPlatform;
    final buffer = StringBuffer()..write('Platform: ${platform.name}');

    if (isWeb) {
      buffer.write(' (Web)');
    } else if (isMobile) {
      buffer.write(' (Mobile)');
    } else if (isDesktop) {
      buffer.write(' (Desktop)');
    }

    if (supportsNativeCode) {
      buffer.write(' - Native Code Supported');
    }

    if (supportsWasm) {
      buffer.write(' - WASM Supported');
    }

    return buffer.toString();
  }

  /// Detects the current platform type.
  /// Uses dart:io for native platforms and kIsWeb for web.
  static PlatformType _detectPlatform() {
    if (kIsWeb) {
      return PlatformType.web;
    }

    // Use dart:io Platform for native platforms
    try {
      if (io.Platform.isAndroid) {
        return PlatformType.android;
      } else if (io.Platform.isIOS) {
        return PlatformType.ios;
      } else if (io.Platform.isWindows) {
        return PlatformType.windows;
      } else if (io.Platform.isMacOS) {
        return PlatformType.macos;
      } else if (io.Platform.isLinux) {
        return PlatformType.linux;
      }
    } on Exception {
      // If dart:io is not available (e.g., in some web contexts), fall back
      // to unknown. This should not happen in normal Flutter native apps,
      // but provides a safety net.
    }

    return PlatformType.unknown;
  }

  /// Detects whether the current platform is mobile.
  static bool _detectIsMobile() {
    if (kIsWeb) {
      return false;
    }

    try {
      return io.Platform.isAndroid || io.Platform.isIOS;
    } on Exception {
      return false;
    }
  }

  /// Detects whether the current platform is desktop.
  static bool _detectIsDesktop() {
    if (kIsWeb) {
      return false;
    }

    try {
      return io.Platform.isWindows ||
          io.Platform.isMacOS ||
          io.Platform.isLinux;
    } on Exception {
      return false;
    }
  }

  /// Checks if the current platform supports a specific capability.
  static bool supportsCapability(final String capability) {
    switch (capability.toLowerCase()) {
      case 'native_code':
        return supportsNativeCode;
      case 'wasm':
        return supportsWasm;
      case 'mobile':
        return isMobile;
      case 'desktop':
        return isDesktop;
      case 'web':
        return isWeb;
      case 'ios':
        return currentPlatform == PlatformType.ios;
      case 'android':
        return currentPlatform == PlatformType.android;
      case 'windows':
        return currentPlatform == PlatformType.windows;
      case 'macos':
        return currentPlatform == PlatformType.macos;
      case 'linux':
        return currentPlatform == PlatformType.linux;
      default:
        return false;
    }
  }

  /// Returns a list of all supported capabilities for the current platform.
  static List<String> get supportedCapabilities {
    final capabilities = <String>[];

    if (supportsNativeCode) {
      capabilities.add('native_code');
    }

    if (supportsWasm) {
      capabilities.add('wasm');
    }

    if (isMobile) {
      capabilities.add('mobile');
    }

    if (isDesktop) {
      capabilities.add('desktop');
    }

    if (isWeb) {
      capabilities.add('web');
    }

    capabilities.add(currentPlatform.name.toLowerCase());

    return capabilities;
  }

  /// Resets the cached platform detection results.
  /// Useful for testing or when platform changes dynamically.
  static void reset() {
    _currentPlatform = null;
    _isWeb = null;
    _isMobile = null;
    _isDesktop = null;
  }

  /// Allows developers to set platform information manually.
  /// This is useful for platform-specific implementations that need to
  /// override the default detection behavior.
  static void setPlatformInfo({
    final PlatformType? platform,
    final bool? isMobile,
    final bool? isDesktop,
  }) {
    if (platform != null) {
      _currentPlatform = platform;
    }
    if (isMobile != null) {
      _isMobile = isMobile;
    }
    if (isDesktop != null) {
      _isDesktop = isDesktop;
    }
  }
}
