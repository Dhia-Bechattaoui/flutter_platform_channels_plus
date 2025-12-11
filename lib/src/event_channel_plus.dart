import 'dart:async' show StreamController, StreamSubscription, Timer, unawaited;
import 'package:flutter/services.dart';
import '_logging.dart';
import 'types.dart';

/// Enhanced event channel implementation for real-time communication.
/// Uses Flutter's `EventChannel` and falls back to simulated events if the
/// platform side isn't implemented.
class EventChannelPlus {
  /// Creates a new event channel with the given name.
  EventChannelPlus(this.name, {this.config = const ChannelConfig()});

  /// Creates an event channel with custom configuration.
  EventChannelPlus.withConfig(final String name, final ChannelConfig config)
    : this(name, config: config);

  /// Creates an event channel optimized for high-frequency events.
  EventChannelPlus.forHighFrequency(final String name)
    : this(
        name,
        config: const ChannelConfig(
          timeout: Duration(seconds: 5),
          retryCount: 1,
        ),
      );

  /// Creates an event channel optimized for debugging.
  EventChannelPlus.forDebug(final String name)
    : this(
        name,
        config: const ChannelConfig(
          timeout: Duration(seconds: 60),
          retryCount: 5,
          enableLogging: true,
        ),
      );

  /// The name of the event channel.
  final String name;

  /// Configuration options for this channel.
  final ChannelConfig config;

  static const String _eventChannelName =
      'flutter_platform_channels_plus/events';
  static const String _methodChannelName =
      'flutter_platform_channels_plus/methods';
  static const EventChannel _sharedEventChannel = EventChannel(
    _eventChannelName,
  );
  static const MethodChannel _sharedMethodChannel = MethodChannel(
    _methodChannelName,
  );

  /// Returns a broadcast stream of events from the platform side.
  ///
  /// Falls back to a simulated stream if the platform does not implement it.
  Stream<dynamic> receiveBroadcastStream([final Object? arguments]) {
    logIfEnabled(
      enabled: config.enableLogging,
      message: 'EventChannelPlus: Starting broadcast stream on channel "$name"',
    );

    final controller = StreamController<dynamic>.broadcast();
    StreamSubscription<dynamic>? subscription;

    void startSimulated() {
      unawaited(subscription?.cancel());
      subscription = _createSimulatedEventStream(arguments).listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
    }

    void startNative() {
      try {
        subscription = _sharedEventChannel
            .receiveBroadcastStream({'channel': name, 'arguments': arguments})
            .listen(
              controller.add,
              onError: (final Object error, final StackTrace stack) {
                if (error is MissingPluginException) {
                  logIfEnabled(
                    enabled: config.enableLogging,
                    message:
                        'EventChannelPlus: Missing plugin for "$name", '
                        'falling back to simulation',
                  );
                  startSimulated();
                } else {
                  controller.addError(error, stack);
                }
              },
              onDone: controller.close,
            );
      } on MissingPluginException {
        startSimulated();
      } on Exception catch (e, stack) {
        controller.addError(e, stack);
      }
    }

    controller
      ..onListen = startNative
      ..onCancel = () async {
        try {
          await subscription?.cancel();
        } on Exception {
          // Ignore cancellation errors (e.g., if stream was already inactive)
        }
      };

    return controller.stream;
  }

  /// Returns a single subscription stream of events.
  ///
  /// Falls back to simulated stream if native is unavailable.
  Stream<dynamic> receiveStream([final Object? arguments]) {
    logIfEnabled(
      enabled: config.enableLogging,
      message: 'EventChannelPlus: Starting single stream on channel "$name"',
    );

    return receiveBroadcastStream(arguments);
  }

  /// Sends an event to the platform side (best-effort).
  ///
  /// If the platform does not support sending, this returns success without
  /// throwing.
  Future<ChannelResult<void>> sendEvent(final Object? event) async {
    try {
      logIfEnabled(
        enabled: config.enableLogging,
        message: 'EventChannelPlus: Sending event on channel "$name": $event',
      );

      await _sharedMethodChannel.invokeMethod('sendEvent', {
        'channel': name,
        'event': event,
      });
      return const ChannelResult.success(null);
    } on MissingPluginException {
      // If not implemented natively, assume best-effort success.
      return const ChannelResult.success(null);
    } on Exception catch (e) {
      logIfEnabled(
        enabled: config.enableLogging,
        message: 'EventChannelPlus: Failed to send event: $e',
      );

      return ChannelResult.error(e.toString());
    }
  }

  /// Creates a simulated event stream for demonstration purposes.
  Stream<dynamic> _createSimulatedEventStream(final Object? arguments) {
    final controller = StreamController<dynamic>.broadcast();

    // Simulate periodic events
    Timer.periodic(const Duration(seconds: 2), (final timer) {
      if (controller.isClosed) {
        timer.cancel();
        return;
      }

      final event = _generateSimulatedEvent(arguments);
      controller.add(event);

      logIfEnabled(
        enabled: config.enableLogging,
        message: 'EventChannelPlus: Generated event: $event',
      );
    });

    // Simulate a completion event after some time
    Timer(const Duration(seconds: 30), () {
      if (!controller.isClosed) {
        unawaited(controller.close());
      }
    });

    return controller.stream;
  }

  /// Generates a simulated event based on the channel name and arguments.
  dynamic _generateSimulatedEvent(final Object? arguments) {
    final timestamp = DateTime.now().toIso8601String();

    switch (name) {
      case 'sensor_data':
        return {
          'type': 'sensor_update',
          'timestamp': timestamp,
          'data': {
            'x': (DateTime.now().millisecondsSinceEpoch % 100) / 100,
            'y': (DateTime.now().millisecondsSinceEpoch % 200) / 200,
            'z': (DateTime.now().millisecondsSinceEpoch % 300) / 300,
          },
          'arguments': arguments,
        };
      case 'network_status':
        return {
          'type': 'network_update',
          'timestamp': timestamp,
          'data': {
            'connected': DateTime.now().millisecondsSinceEpoch.isEven,
            'strength': (DateTime.now().millisecondsSinceEpoch % 100),
            'type': [
              'wifi',
              'cellular',
              'ethernet',
            ][DateTime.now().millisecondsSinceEpoch % 3],
          },
          'arguments': arguments,
        };
      case 'user_activity':
        return {
          'type': 'activity_update',
          'timestamp': timestamp,
          'data': {
            'action': [
              'tap',
              'swipe',
              'long_press',
            ][DateTime.now().millisecondsSinceEpoch % 3],
            'location': {
              'x': (DateTime.now().millisecondsSinceEpoch % 400),
              'y': (DateTime.now().millisecondsSinceEpoch % 600),
            },
            'intensity': (DateTime.now().millisecondsSinceEpoch % 100) / 100,
          },
          'arguments': arguments,
        };
      default:
        return {
          'type': 'generic_event',
          'timestamp': timestamp,
          'channel': name,
          'arguments': arguments,
          'sequence': DateTime.now().millisecondsSinceEpoch,
        };
    }
  }

  @override
  String toString() => 'EventChannelPlus(name: $name, config: $config)';
}
