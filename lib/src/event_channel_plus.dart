import 'dart:async';
import 'types.dart';

/// Enhanced event channel implementation for real-time communication.
class EventChannelPlus {
  /// Creates a new event channel with the given name.
  EventChannelPlus(
    this.name, {
    this.config = const ChannelConfig(),
  });

  /// The name of the event channel.
  final String name;

  /// Configuration options for this channel.
  final ChannelConfig config;

  /// Returns a broadcast stream of events from the platform side.
  ///
  /// This stream can be listened to by multiple listeners.
  /// Events are received asynchronously from the native platform.
  Stream<dynamic> receiveBroadcastStream([dynamic arguments]) {
    if (config.enableLogging) {
      print('EventChannelPlus: Starting broadcast stream on channel "$name"');
    }

    // In a real implementation, this would use Flutter's EventChannel
    return _createSimulatedEventStream(arguments);
  }

  /// Returns a single subscription stream of events.
  ///
  /// This stream can only have one listener at a time.
  /// Useful when you need exclusive access to the event stream.
  Stream<dynamic> receiveStream([dynamic arguments]) {
    if (config.enableLogging) {
      print('EventChannelPlus: Starting single stream on channel "$name"');
    }

    return _createSimulatedEventStream(arguments).asBroadcastStream();
  }

  /// Sends an event to the platform side.
  ///
  /// [event] is the event data to send.
  ///
  /// Returns a [ChannelResult] indicating success or failure.
  Future<ChannelResult<void>> sendEvent(dynamic event) async {
    try {
      if (config.enableLogging) {
        print('EventChannelPlus: Sending event on channel "$name": $event');
      }

      // Simulate sending event to platform
      await _simulateEventSending(event);

      if (config.enableLogging) {
        print('EventChannelPlus: Event sent successfully');
      }

      return const ChannelResult.success(null);
    } catch (e) {
      if (config.enableLogging) {
        print('EventChannelPlus: Failed to send event: $e');
      }

      return ChannelResult.error(e.toString());
    }
  }

  /// Creates a simulated event stream for demonstration purposes.
  /// In a real implementation, this would use Flutter's EventChannel.
  Stream<dynamic> _createSimulatedEventStream(dynamic arguments) {
    final controller = StreamController<dynamic>.broadcast();

    // Simulate periodic events
    Timer.periodic(const Duration(seconds: 2), (timer) {
      if (controller.isClosed) {
        timer.cancel();
        return;
      }

      final event = _generateSimulatedEvent(arguments);
      controller.add(event);

      if (config.enableLogging) {
        print('EventChannelPlus: Generated event: $event');
      }
    });

    // Simulate a completion event after some time
    Timer(const Duration(seconds: 30), () {
      if (!controller.isClosed) {
        controller.close();
      }
    });

    return controller.stream;
  }

  /// Generates a simulated event based on the channel name and arguments.
  dynamic _generateSimulatedEvent(dynamic arguments) {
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
            'connected': DateTime.now().millisecondsSinceEpoch % 2 == 0,
            'strength': (DateTime.now().millisecondsSinceEpoch % 100),
            'type': [
              'wifi',
              'cellular',
              'ethernet'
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
              'long_press'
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

  /// Simulates sending an event to the platform side.
  Future<void> _simulateEventSending(dynamic event) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 100));

    // Simulate potential failure
    if (event is Map && event['should_fail'] == true) {
      throw Exception('Simulated event sending failure');
    }
  }

  /// Creates an event channel with custom configuration.
  ///
  /// [name] is the name of the event channel.
  /// [config] is the configuration options.
  ///
  /// Returns a new [EventChannelPlus] instance.
  static EventChannelPlus withConfig(
    String name,
    ChannelConfig config,
  ) {
    return EventChannelPlus(name, config: config);
  }

  /// Creates an event channel optimized for high-frequency events.
  ///
  /// [name] is the name of the event channel.
  ///
  /// Returns a new [EventChannelPlus] instance with optimized settings.
  static EventChannelPlus forHighFrequency(String name) {
    return EventChannelPlus(
      name,
      config: const ChannelConfig(
        timeout: Duration(seconds: 5),
        retryCount: 1,
        enableLogging: false,
      ),
    );
  }

  /// Creates an event channel optimized for debugging.
  ///
  /// [name] is the name of the event channel.
  ///
  /// Returns a new [EventChannelPlus] instance with debug settings.
  static EventChannelPlus forDebug(String name) {
    return EventChannelPlus(
      name,
      config: const ChannelConfig(
        timeout: Duration(seconds: 60),
        retryCount: 5,
        enableLogging: true,
      ),
    );
  }

  @override
  String toString() {
    return 'EventChannelPlus(name: $name, config: $config)';
  }
}
