import 'dart:async';

import 'package:flutter/services.dart';

import '_logging.dart';
import 'exceptions.dart';
import 'types.dart';

/// Enhanced method channel implementation with better error handling and
/// configuration. Uses real `MethodChannel` calls and falls back to simulated
/// responses if the platform side is not implemented (e.g., during
/// development).
class MethodChannelPlus {
  /// Creates a new method channel with the given name.
  MethodChannelPlus(this.name, {this.config = const ChannelConfig()})
    : _channel = _sharedChannel;

  /// The name of the method channel.
  final String name;

  /// Configuration options for this channel.
  final ChannelConfig config;

  /// Underlying shared Flutter method channel.
  static const String _channelName = 'flutter_platform_channels_plus/methods';
  static const MethodChannel _sharedChannel = MethodChannel(_channelName);

  /// Instance reference to the shared channel.
  final MethodChannel _channel;

  /// Invokes a method on the platform side.
  ///
  /// Returns a [ChannelResult] containing the result or error. If the platform
  /// does not implement the method, a simulated response is returned to keep
  /// development flows working.
  Future<ChannelResult<dynamic>> invokeMethod(
    final String method, [
    final Object? arguments,
  ]) async {
    try {
      logIfEnabled(
        enabled: config.enableLogging,
        message:
            'MethodChannelPlus: Invoking method "$method" on channel '
            '"$name"',
      );

      final result = await _invokeNative(method, arguments);

      logIfEnabled(
        enabled: config.enableLogging,
        message: 'MethodChannelPlus: Method "$method" completed successfully',
      );

      return ChannelResult.success(result);
    } on MissingPluginException {
      // Fallback to simulated behavior when the native side is not present.
      final simulated = await _simulateMethodInvocation(method, arguments);
      return ChannelResult.success(simulated);
    } on Exception catch (e) {
      logIfEnabled(
        enabled: config.enableLogging,
        message: 'MethodChannelPlus: Method "$method" failed: $e',
      );

      return ChannelResult.error(e.toString());
    }
  }

  /// Invokes a method and returns the result directly, throwing an exception on
  /// error.
  ///
  /// [method] is the name of the method to invoke.
  /// [arguments] are the arguments to pass to the method.
  ///
  /// Throws a [MethodInvocationException] if the method fails.
  Future<T> invokeMethodStrict<T>(
    final String method, [
    final Object? arguments,
  ]) async {
    final result = await invokeMethod(method, arguments);

    if (result.isSuccess) {
      final data = result.data;
      if (data is T) {
        return data;
      }
      // Attempt map conversion for loose platform map types
      if (data is Map) {
        final converted = Map<String, dynamic>.from(
          data.map((final key, final value) => MapEntry(key.toString(), value)),
        );
        return converted as T;
      }
      throw MethodInvocationException(
        'Method invocation returned unexpected type',
        'Expected $T but got ${data.runtimeType}',
        method,
        arguments,
      );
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
    final String method, [
    final Object? arguments,
    final int? maxRetries,
  ]) async {
    final retries = maxRetries ?? config.retryCount;
    var attempts = 0;

    while (attempts <= retries) {
      try {
        if (config.enableLogging && attempts > 0) {
          logIfEnabled(
            enabled: true,
            message:
                'MethodChannelPlus: Retry attempt $attempts for method '
                '"$method"',
          );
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
          await Future<void>.delayed(Duration(milliseconds: 100 * attempts));
        }
      } on Exception catch (e) {
        attempts++;
        if (attempts > retries) {
          return ChannelResult.error(e.toString());
        }

        logIfEnabled(
          enabled: config.enableLogging,
          message: 'MethodChannelPlus: Retry attempt $attempts failed: $e',
        );

        await Future<void>.delayed(Duration(milliseconds: 100 * attempts));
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
    final String method, [
    final Object? arguments,
    final Duration? timeout,
  ]) async {
    final timeoutDuration = timeout ?? config.timeout;

    try {
      final result = await invokeMethod(
        method,
        arguments,
      ).timeout(timeoutDuration);

      return result;
    } on TimeoutException {
      return ChannelResult.error(
        'Method invocation timed out after ${timeoutDuration.inMilliseconds}ms',
      );
    }
  }

  /// Performs the actual native method call.
  Future<dynamic> _invokeNative(final String method, final Object? arguments) =>
      _channel.invokeMethod<dynamic>('invoke', {
        'channel': name,
        'method': method,
        'arguments': arguments,
      });

  /// Checks if an error is retryable.
  bool _isRetryableError(final String? error) {
    if (error == null) {
      return false;
    }

    final lowerError = error.toLowerCase();
    return lowerError.contains('timeout') ||
        lowerError.contains('network') ||
        lowerError.contains('connection') ||
        lowerError.contains('temporary');
  }

  /// Simulates a method invocation for demonstration purposes.
  /// In a real implementation, this would use Flutter's MethodChannel.
  Future<dynamic> _simulateMethodInvocation(
    final String method,
    final Object? arguments,
  ) async {
    // Simulate network delay
    await Future<void>.delayed(const Duration(milliseconds: 50));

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
        final action = arguments is Map
            ? (arguments['action'] as String?) ?? 'unknown'
            : 'unknown';
        return {
          'action': action,
          'status': 'success',
          'result': 'action_completed',
        };
      default:
        return {'method': method, 'arguments': arguments, 'status': 'handled'};
    }
  }

  @override
  String toString() => 'MethodChannelPlus(name: $name, config: $config)';
}
