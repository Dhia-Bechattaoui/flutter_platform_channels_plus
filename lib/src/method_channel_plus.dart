import 'dart:async';
import 'exceptions.dart';
import 'types.dart';

/// Enhanced method channel implementation with better error handling and configuration.
class MethodChannelPlus {
  /// Creates a new method channel with the given name.
  MethodChannelPlus(
    this.name, {
    this.config = const ChannelConfig(),
  });

  /// The name of the method channel.
  final String name;

  /// Configuration options for this channel.
  final ChannelConfig config;

  /// Invokes a method on the platform side.
  ///
  /// [method] is the name of the method to invoke.
  /// [arguments] are the arguments to pass to the method.
  ///
  /// Returns a [ChannelResult] containing the result or error.
  Future<ChannelResult<dynamic>> invokeMethod(
    String method, [
    dynamic arguments,
  ]) async {
    try {
      if (config.enableLogging) {
        print(
            'MethodChannelPlus: Invoking method "$method" on channel "$name"');
      }

      // Simulate platform channel invocation
      // In a real implementation, this would use Flutter's MethodChannel
      final result = await _simulateMethodInvocation(method, arguments);

      if (config.enableLogging) {
        print('MethodChannelPlus: Method "$method" completed successfully');
      }

      return ChannelResult.success(result);
    } catch (e) {
      if (config.enableLogging) {
        print('MethodChannelPlus: Method "$method" failed: $e');
      }

      return ChannelResult.error(e.toString());
    }
  }

  /// Invokes a method and returns the result directly, throwing an exception on error.
  ///
  /// [method] is the name of the method to invoke.
  /// [arguments] are the arguments to pass to the method.
  ///
  /// Throws a [MethodInvocationException] if the method fails.
  Future<T> invokeMethodStrict<T>(
    String method, [
    dynamic arguments,
  ]) async {
    final result = await invokeMethod(method, arguments);

    if (result.isSuccess) {
      return result.data as T;
    }

    throw MethodInvocationException(
      'Method invocation failed',
      result.error,
      method,
      arguments,
    );
  }

  /// Invokes a method with retry logic.
  ///
  /// [method] is the name of the method to invoke.
  /// [arguments] are the arguments to pass to the method.
  /// [maxRetries] is the maximum number of retry attempts (overrides config).
  ///
  /// Returns a [ChannelResult] containing the result or error.
  Future<ChannelResult<dynamic>> invokeMethodWithRetry(
    String method, [
    dynamic arguments,
    int? maxRetries,
  ]) async {
    final retries = maxRetries ?? config.retryCount;
    int attempts = 0;

    while (attempts <= retries) {
      try {
        if (config.enableLogging && attempts > 0) {
          print(
              'MethodChannelPlus: Retry attempt $attempts for method "$method"');
        }

        final result = await invokeMethod(method, arguments);
        if (result.isSuccess) {
          return result;
        }

        // If it's not a retryable error, return immediately
        if (!_isRetryableError(result.error)) {
          return result;
        }

        attempts++;
        if (attempts <= retries) {
          await Future.delayed(Duration(milliseconds: 100 * attempts));
        }
      } catch (e) {
        attempts++;
        if (attempts > retries) {
          return ChannelResult.error(e.toString());
        }

        if (config.enableLogging) {
          print('MethodChannelPlus: Retry attempt $attempts failed: $e');
        }

        await Future.delayed(Duration(milliseconds: 100 * attempts));
      }
    }

    return ChannelResult.error('Method failed after $retries retry attempts');
  }

  /// Invokes a method with timeout.
  ///
  /// [method] is the name of the method to invoke.
  /// [arguments] are the arguments to pass to the method.
  /// [timeout] is the timeout duration (overrides config).
  ///
  /// Returns a [ChannelResult] containing the result or error.
  Future<ChannelResult<dynamic>> invokeMethodWithTimeout(
    String method, [
    dynamic arguments,
    Duration? timeout,
  ]) async {
    final timeoutDuration = timeout ?? config.timeout;

    try {
      final result =
          await invokeMethod(method, arguments).timeout(timeoutDuration);

      return result;
    } on TimeoutException {
      return ChannelResult.error(
        'Method invocation timed out after ${timeoutDuration.inMilliseconds}ms',
      );
    }
  }

  /// Checks if an error is retryable.
  bool _isRetryableError(String? error) {
    if (error == null) return false;

    final lowerError = error.toLowerCase();
    return lowerError.contains('timeout') ||
        lowerError.contains('network') ||
        lowerError.contains('connection') ||
        lowerError.contains('temporary');
  }

  /// Simulates a method invocation for demonstration purposes.
  /// In a real implementation, this would use Flutter's MethodChannel.
  Future<dynamic> _simulateMethodInvocation(
    String method,
    dynamic arguments,
  ) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 50));

    // Simulate different method responses
    switch (method) {
      case 'getPlatformInfo':
        return {
          'platform': 'simulated',
          'version': '1.0.0',
          'capabilities': ['method_channel', 'event_channel'],
        };
      case 'getData':
        return {
          'data': arguments ?? 'default_data',
          'timestamp': DateTime.now().toIso8601String(),
        };
      case 'performAction':
        if (arguments is Map && arguments['action'] == 'fail') {
          throw Exception('Simulated failure for testing');
        }
        return {
          'action': arguments?['action'] ?? 'unknown',
          'status': 'success',
          'result': 'action_completed',
        };
      default:
        return {
          'method': method,
          'arguments': arguments,
          'status': 'handled',
        };
    }
  }

  @override
  String toString() {
    return 'MethodChannelPlus(name: $name, config: $config)';
  }
}
