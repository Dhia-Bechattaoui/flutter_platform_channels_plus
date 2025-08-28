/// Represents the result of a platform channel operation.
class ChannelResult<T> {
  /// Creates a successful result.
  const ChannelResult.success(this.data)
      : isSuccess = true,
        error = null;

  /// Creates an error result.
  const ChannelResult.error(this.error)
      : isSuccess = false,
        data = null;

  /// Whether the operation was successful.
  final bool isSuccess;

  /// The data returned from the operation (if successful).
  final T? data;

  /// The error that occurred (if unsuccessful).
  final String? error;

  /// Returns the data if successful, otherwise throws an exception.
  T get requireData {
    if (isSuccess && data != null) {
      return data as T;
    }
    throw StateError('No data available: $error');
  }

  /// Maps the data to a new type if successful.
  ChannelResult<R> map<R>(R Function(T) mapper) {
    if (isSuccess && data != null) {
      return ChannelResult.success(mapper(data as T));
    }
    return ChannelResult.error(error);
  }

  @override
  String toString() {
    if (isSuccess) {
      return 'ChannelResult.success($data)';
    }
    return 'ChannelResult.error($error)';
  }
}

/// Supported platform types.
enum PlatformType {
  /// iOS platform
  ios,

  /// Android platform
  android,

  /// Web platform
  web,

  /// Windows platform
  windows,

  /// macOS platform
  macos,

  /// Linux platform
  linux,

  /// Unknown platform
  unknown;

  /// Returns the platform name as a string.
  String get name {
    switch (this) {
      case PlatformType.ios:
        return 'iOS';
      case PlatformType.android:
        return 'Android';
      case PlatformType.web:
        return 'Web';
      case PlatformType.windows:
        return 'Windows';
      case PlatformType.macos:
        return 'macOS';
      case PlatformType.linux:
        return 'Linux';
      case PlatformType.unknown:
        return 'Unknown';
    }
  }

  /// Returns whether this platform supports native code execution.
  bool get supportsNativeCode {
    switch (this) {
      case PlatformType.ios:
      case PlatformType.android:
      case PlatformType.windows:
      case PlatformType.macos:
      case PlatformType.linux:
        return true;
      case PlatformType.web:
        return false;
      case PlatformType.unknown:
        return false;
    }
  }

  /// Returns whether this platform supports WASM.
  bool get supportsWasm {
    return this == PlatformType.web;
  }
}

/// Configuration options for platform channels.
class ChannelConfig {
  /// Creates a new channel configuration.
  const ChannelConfig({
    this.timeout = const Duration(seconds: 30),
    this.retryCount = 3,
    this.enableLogging = false,
  });

  /// Timeout for channel operations.
  final Duration timeout;

  /// Number of retry attempts for failed operations.
  final int retryCount;

  /// Whether to enable debug logging.
  final bool enableLogging;

  /// Creates a copy of this configuration with the given fields replaced.
  ChannelConfig copyWith({
    Duration? timeout,
    int? retryCount,
    bool? enableLogging,
  }) {
    return ChannelConfig(
      timeout: timeout ?? this.timeout,
      retryCount: retryCount ?? this.retryCount,
      enableLogging: enableLogging ?? this.enableLogging,
    );
  }

  @override
  String toString() {
    return 'ChannelConfig(timeout: $timeout, retryCount: $retryCount, enableLogging: $enableLogging)';
  }
}
