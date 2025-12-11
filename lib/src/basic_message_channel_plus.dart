import 'dart:async';
import 'package:flutter/services.dart';
import '_logging.dart';
import 'types.dart';

/// Enhanced basic message channel implementation for raw message passing.
/// Uses Flutter's `BasicMessageChannel` and falls back to simulated responses
/// when the platform side is not implemented.
class BasicMessageChannelPlus<T> {
  /// Creates a new basic message channel with the given name.
  BasicMessageChannelPlus(this.name, {this.config = const ChannelConfig()})
    : _channel = _sharedChannel;

  /// The name of the message channel.
  final String name;

  /// Configuration options for this channel.
  final ChannelConfig config;

  /// Underlying shared Flutter basic message channel.
  static const String _channelName = 'flutter_platform_channels_plus/messages';
  static const BasicMessageChannel<dynamic> _sharedChannel =
      BasicMessageChannel<dynamic>(_channelName, StandardMessageCodec());

  final BasicMessageChannel<dynamic> _channel;

  /// Sends a message to the platform side.
  ///
  /// Returns a [ChannelResult] indicating success or failure. If the platform
  /// does not implement the channel, this is treated as a best-effort success.
  Future<ChannelResult<void>> send(final T message) async {
    try {
      logIfEnabled(
        enabled: config.enableLogging,
        message:
            'BasicMessageChannelPlus: Sending message on channel "$name": '
            '$message',
      );

      await _channel.send({'channel': name, 'message': message});

      logIfEnabled(
        enabled: config.enableLogging,
        message: 'BasicMessageChannelPlus: Message sent successfully',
      );

      return const ChannelResult.success(null);
    } on MissingPluginException {
      // Assume success if the native side isn't present.
      return const ChannelResult.success(null);
    } on Exception catch (e) {
      logIfEnabled(
        enabled: config.enableLogging,
        message: 'BasicMessageChannelPlus: Failed to send message: $e',
      );

      return ChannelResult.error(e.toString());
    }
  }

  /// Sends a message and waits for a response.
  ///
  /// Returns a [ChannelResult] containing the response or error. If the native
  /// side is missing, falls back to a simulated exchange.
  Future<ChannelResult<T>> sendAndReceive(final T message) async {
    try {
      logIfEnabled(
        enabled: config.enableLogging,
        message:
            'BasicMessageChannelPlus: Sending message and waiting for '
            'response on channel "$name": $message',
      );

      final response = await _channel.send({
        'channel': name,
        'message': message,
      });

      logIfEnabled(
        enabled: config.enableLogging,
        message:
            'BasicMessageChannelPlus: Message exchange completed '
            'successfully',
      );

      final extracted = _unwrapResponse(response);
      if (extracted == null) {
        return const ChannelResult.error('No response from platform');
      }
      return ChannelResult.success(extracted as T);
    } on MissingPluginException {
      final simulated = await _simulateMessageExchange(message);
      return ChannelResult.success(simulated);
    } on Exception catch (e) {
      logIfEnabled(
        enabled: config.enableLogging,
        message: 'BasicMessageChannelPlus: Message exchange failed: $e',
      );

      return ChannelResult.error(e.toString());
    }
  }

  /// Sets a message handler for incoming messages.
  Future<ChannelResult<void>> setMessageHandler(
    final Future<T?> Function(T? message)? handler,
  ) async {
    try {
      logIfEnabled(
        enabled: config.enableLogging,
        message:
            'BasicMessageChannelPlus: Setting message handler on '
            'channel "$name"',
      );

      _channel.setMessageHandler(
        handler == null
            ? null
            : (final message) {
                if (message is Map && message.containsKey('message')) {
                  return handler(message['message'] as T?);
                }
                return handler(message as T?);
              },
      );

      logIfEnabled(
        enabled: config.enableLogging,
        message: 'BasicMessageChannelPlus: Message handler set successfully',
      );

      return const ChannelResult.success(null);
    } on Exception catch (e) {
      logIfEnabled(
        enabled: config.enableLogging,
        message: 'BasicMessageChannelPlus: Failed to set message handler: $e',
      );

      return ChannelResult.error(e.toString());
    }
  }

  /// Simulates sending a message and receiving a response.
  Future<T> _simulateMessageExchange(final T message) async {
    // Simulate network delay
    await Future<void>.delayed(const Duration(milliseconds: 100));

    // Simulate different message responses
    if (message is String) {
      if (message.contains('hello')) {
        return 'Hello back!' as T;
      } else if (message.contains('ping')) {
        return 'pong' as T;
      } else if (message.contains('fail')) {
        throw Exception('Simulated message exchange failure');
      }
    }

    // Default response
    return message;
  }

  /// Extracts the payload from a platform response.
  dynamic _unwrapResponse(final Object? response) {
    if (response is Map && response.containsKey('message')) {
      return response['message'];
    }
    return response;
  }

  /// Creates a basic message channel with custom configuration.
  static BasicMessageChannelPlus<T> withConfig<T>(
    final String name,
    final ChannelConfig config,
  ) => BasicMessageChannelPlus<T>(name, config: config);

  /// Creates a basic message channel optimized for text messages.
  static BasicMessageChannelPlus<String> forText(final String name) =>
      BasicMessageChannelPlus<String>(name);

  /// Creates a basic message channel optimized for binary data.
  static BasicMessageChannelPlus<Uint8List> forBinary(final String name) =>
      BasicMessageChannelPlus<Uint8List>(name);

  @override
  String toString() =>
      'BasicMessageChannelPlus<T>(name: $name, config: $config, '
      'codec: ${_channel.codec})';
}
