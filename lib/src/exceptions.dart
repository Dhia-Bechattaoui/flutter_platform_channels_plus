/// Base exception for all platform channel related errors.
abstract class PlatformChannelException implements Exception {
  /// Creates a new platform channel exception.
  const PlatformChannelException(this.message, [this.details]);

  /// The error message.
  final String message;

  /// Additional error details.
  final String? details;

  @override
  String toString() {
    const className = 'PlatformChannelException';
    if (details != null) {
      return '$className: $message\nDetails: $details';
    }
    return '$className: $message';
  }
}

/// Exception thrown when a method invocation fails.
class MethodInvocationException extends PlatformChannelException {
  /// Creates a new method invocation exception.
  const MethodInvocationException(
    super.message, [
    super.details,
    this.methodName,
    this.arguments,
  ]);

  /// The name of the method that failed.
  final String? methodName;

  /// The arguments passed to the method.
  final dynamic arguments;

  @override
  String toString() {
    const className = 'MethodInvocationException';
    final buffer = StringBuffer()..write('$className: $message');
    if (methodName != null) {
      buffer.write('\nMethod: $methodName');
    }
    if (arguments != null) {
      buffer.write('\nArguments: $arguments');
    }
    if (details != null) {
      buffer.write('\nDetails: $details');
    }
    return buffer.toString();
  }
}

/// Exception thrown when a platform channel operation times out.
class ChannelTimeoutException extends PlatformChannelException {
  /// Creates a new channel timeout exception.
  const ChannelTimeoutException(super.message, [super.details, this.timeout]);

  /// The timeout duration that was exceeded.
  final Duration? timeout;

  @override
  String toString() {
    const className = 'ChannelTimeoutException';
    final buffer = StringBuffer()..write('$className: $message');
    if (timeout != null) {
      buffer.write('\nTimeout: ${timeout!.inMilliseconds}ms');
    }
    if (details != null) {
      buffer.write('\nDetails: $details');
    }
    return buffer.toString();
  }
}

/// Exception thrown when a platform is not supported.
class UnsupportedPlatformException extends PlatformChannelException {
  /// Creates a new unsupported platform exception.
  const UnsupportedPlatformException(
    super.message, [
    super.details,
    this.platform,
    this.requiredCapability,
  ]);

  /// The platform that is not supported.
  final String? platform;

  /// The capability that is required but not available.
  final String? requiredCapability;

  @override
  String toString() {
    const className = 'UnsupportedPlatformException';
    final buffer = StringBuffer()..write('$className: $message');
    if (platform != null) {
      buffer.write('\nPlatform: $platform');
    }
    if (requiredCapability != null) {
      buffer.write('\nRequired Capability: $requiredCapability');
    }
    if (details != null) {
      buffer.write('\nDetails: $details');
    }
    return buffer.toString();
  }
}

/// Exception thrown when a channel is not available.
class ChannelNotAvailableException extends PlatformChannelException {
  /// Creates a new channel not available exception.
  const ChannelNotAvailableException(
    super.message, [
    super.details,
    this.channelName,
  ]);

  /// The name of the channel that is not available.
  final String? channelName;

  @override
  String toString() {
    const className = 'ChannelNotAvailableException';
    final buffer = StringBuffer()..write('$className: $message');
    if (channelName != null) {
      buffer.write('\nChannel: $channelName');
    }
    if (details != null) {
      buffer.write('\nDetails: $details');
    }
    return buffer.toString();
  }
}

/// Exception thrown when invalid arguments are provided.
class InvalidArgumentException extends PlatformChannelException {
  /// Creates a new invalid argument exception.
  const InvalidArgumentException(
    super.message, [
    super.details,
    this.argumentName,
    this.expectedType,
    this.actualValue,
  ]);

  /// The name of the invalid argument.
  final String? argumentName;

  /// The expected type of the argument.
  final String? expectedType;

  /// The actual value that was provided.
  final dynamic actualValue;

  @override
  String toString() {
    const className = 'InvalidArgumentException';
    final buffer = StringBuffer()..write('$className: $message');
    if (argumentName != null) {
      buffer.write('\nArgument: $argumentName');
    }
    if (expectedType != null) {
      buffer.write('\nExpected Type: $expectedType');
    }
    if (actualValue != null) {
      buffer.write('\nActual Value: $actualValue');
    }
    if (details != null) {
      buffer.write('\nDetails: $details');
    }
    return buffer.toString();
  }
}
