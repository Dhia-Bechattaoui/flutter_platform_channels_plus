import 'dart:typed_data';

import 'package:flutter_platform_channels_plus/flutter_platform_channels_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlatformDetector Tests', () {
    test('should detect platform type', () {
      final platform = PlatformDetector.currentPlatform;
      expect(platform, isA<PlatformType>());
    });

    test('should provide platform capabilities', () {
      final capabilities = PlatformDetector.supportedCapabilities;
      expect(capabilities, isA<List<String>>());
      expect(capabilities.isNotEmpty, isTrue);
    });

    test('should check specific capabilities', () {
      final supportsWeb = PlatformDetector.supportsCapability('web');
      expect(supportsWeb, isA<bool>());
    });

    test('should reset cached values', () {
      PlatformDetector.reset();
      // This should not throw an exception
      expect(PlatformDetector.currentPlatform, isA<PlatformType>());
    });
  });

  group('MethodChannelPlus Tests', () {
    test('should create method channel with default config', () {
      final channel = MethodChannelPlus('test_channel');
      expect(channel.name, equals('test_channel'));
      expect(channel.config.timeout, equals(const Duration(seconds: 30)));
    });

    test('should create method channel with custom config', () {
      const config = ChannelConfig(
        timeout: Duration(seconds: 60),
        retryCount: 5,
        enableLogging: true,
      );
      final channel = MethodChannelPlus('test_channel', config: config);
      expect(channel.config.timeout, equals(const Duration(seconds: 60)));
      expect(channel.config.retryCount, equals(5));
      expect(channel.config.enableLogging, isTrue);
    });

    test('should invoke method successfully', () async {
      final channel = MethodChannelPlus('test_channel');
      final result = await channel.invokeMethod('getData');

      expect(result.isSuccess, isTrue);
      expect(result.data, isNotNull);
    });

    test('should handle method invocation with arguments', () async {
      final channel = MethodChannelPlus('test_channel');
      final result = await channel.invokeMethod('getData', {'key': 'value'});

      expect(result.isSuccess, isTrue);
      expect(result.data, isNotNull);
    });

    test('should invoke method with strict typing', () async {
      final channel = MethodChannelPlus('test_channel');
      final result = await channel.invokeMethodStrict<Map<String, dynamic>>(
        'getData',
      );

      expect(result, isA<Map<String, dynamic>>());
    });

    test('should invoke method with retry', () async {
      final channel = MethodChannelPlus('test_channel');
      final result = await channel.invokeMethodWithRetry('getData');

      expect(result.isSuccess, isTrue);
    });

    test('should invoke method with timeout', () async {
      final channel = MethodChannelPlus('test_channel');
      final result = await channel.invokeMethodWithTimeout('getData');

      expect(result.isSuccess, isTrue);
    });
  });

  group('EventChannelPlus Tests', () {
    test('should create event channel with default config', () {
      final channel = EventChannelPlus('test_events');
      expect(channel.name, equals('test_events'));
      expect(channel.config.timeout, equals(const Duration(seconds: 30)));
    });

    test('should create event channel with custom config', () {
      const config = ChannelConfig(
        timeout: Duration(seconds: 60),
        retryCount: 5,
        enableLogging: true,
      );
      final channel = EventChannelPlus('test_events', config: config);
      expect(channel.config.timeout, equals(const Duration(seconds: 60)));
    });

    test('should provide broadcast stream', () {
      final channel = EventChannelPlus('test_events');
      final stream = channel.receiveBroadcastStream();

      expect(stream, isA<Stream<dynamic>>());
    });

    test('should provide single stream', () {
      final channel = EventChannelPlus('test_events');
      final stream = channel.receiveStream();

      expect(stream, isA<Stream<dynamic>>());
    });

    test('should send event successfully', () async {
      final channel = EventChannelPlus('test_events');
      final result = await channel.sendEvent({'type': 'test'});

      expect(result.isSuccess, isTrue);
    });

    test('should create high frequency channel', () {
      final channel = EventChannelPlus.forHighFrequency('sensors');
      expect(channel.config.timeout, equals(const Duration(seconds: 5)));
      expect(channel.config.retryCount, equals(1));
      expect(channel.config.enableLogging, isFalse);
    });

    test('should create debug channel', () {
      final channel = EventChannelPlus.forDebug('debug');
      expect(channel.config.timeout, equals(const Duration(seconds: 60)));
      expect(channel.config.retryCount, equals(5));
      expect(channel.config.enableLogging, isTrue);
    });
  });

  group('BasicMessageChannelPlus Tests', () {
    test('should create message channel with default config', () {
      final channel = BasicMessageChannelPlus<String>('test_messages');
      expect(channel.name, equals('test_messages'));
      expect(channel.config.timeout, equals(const Duration(seconds: 30)));
    });

    test('should create message channel with custom config', () {
      const config = ChannelConfig(
        timeout: Duration(seconds: 60),
        retryCount: 5,
        enableLogging: true,
      );
      final channel = BasicMessageChannelPlus<String>(
        'test_messages',
        config: config,
      );
      expect(channel.config.timeout, equals(const Duration(seconds: 60)));
    });

    test('should send message successfully', () async {
      final channel = BasicMessageChannelPlus<String>('test_messages');
      final result = await channel.send('Hello World');

      expect(result.isSuccess, isTrue);
    });

    test('should send and receive message', () async {
      final channel = BasicMessageChannelPlus<String>('test_messages');
      final result = await channel.sendAndReceive('ping');

      expect(result.isSuccess, isTrue);
      expect(result.data, isNotNull);
    });

    test('should set message handler', () async {
      final channel = BasicMessageChannelPlus<String>('test_messages');
      final result = await channel.setMessageHandler(
        (final message) async => 'Response to: $message',
      );

      expect(result.isSuccess, isTrue);
    });

    test('should create text channel', () {
      final channel = BasicMessageChannelPlus.forText('text_messages');
      expect(channel, isA<BasicMessageChannelPlus<String>>());
    });

    test('should create binary channel', () {
      final channel = BasicMessageChannelPlus.forBinary('binary_messages');
      expect(channel, isA<BasicMessageChannelPlus<Uint8List>>());
    });

    test('should create channel with config', () {
      const config = ChannelConfig(enableLogging: true);
      final channel = BasicMessageChannelPlus.withConfig<String>(
        'test_messages',
        config,
      );
      expect(channel.config.enableLogging, isTrue);
    });
  });

  group('ChannelConfig Tests', () {
    test('should create config with default values', () {
      const config = ChannelConfig();
      expect(config.timeout, equals(const Duration(seconds: 30)));
      expect(config.retryCount, equals(3));
      expect(config.enableLogging, isFalse);
    });

    test('should create config with custom values', () {
      const config = ChannelConfig(
        timeout: Duration(seconds: 60),
        retryCount: 5,
        enableLogging: true,
      );
      expect(config.timeout, equals(const Duration(seconds: 60)));
      expect(config.retryCount, equals(5));
      expect(config.enableLogging, isTrue);
    });

    test('should copy config with new values', () {
      const original = ChannelConfig();
      final copied = original.copyWith(
        timeout: const Duration(seconds: 60),
        enableLogging: true,
      );

      expect(copied.timeout, equals(const Duration(seconds: 60)));
      expect(copied.retryCount, equals(3)); // unchanged
      expect(copied.enableLogging, isTrue);
    });
  });

  group('ChannelResult Tests', () {
    test('should create success result', () {
      const result = ChannelResult.success('data');
      expect(result.isSuccess, isTrue);
      expect(result.data, equals('data'));
      expect(result.error, isNull);
    });

    test('should create error result', () {
      const result = ChannelResult<dynamic>.error('error message');
      expect(result.isSuccess, isFalse);
      expect(result.data, isNull);
      expect(result.error, equals('error message'));
    });

    test('should require data from success result', () {
      const result = ChannelResult.success('data');
      expect(result.requireData, equals('data'));
    });

    test('should throw when requiring data from error result', () {
      const result = ChannelResult<dynamic>.error('error message');
      expect(() => result.requireData, throwsStateError);
    });

    test('should map success result', () {
      const result = ChannelResult.success(42);
      final mapped = result.map((final value) => value * 2);

      expect(mapped.isSuccess, isTrue);
      expect(mapped.data, equals(84));
    });

    test('should map error result', () {
      const result = ChannelResult<dynamic>.error('error message');
      final mapped = result.map((final value) => (value as int) * 2);

      expect(mapped.isSuccess, isFalse);
      expect(mapped.error, equals('error message'));
    });
  });

  group('PlatformType Tests', () {
    test('should provide platform names', () {
      expect(PlatformType.ios.name, equals('iOS'));
      expect(PlatformType.android.name, equals('Android'));
      expect(PlatformType.web.name, equals('Web'));
      expect(PlatformType.windows.name, equals('Windows'));
      expect(PlatformType.macos.name, equals('macOS'));
      expect(PlatformType.linux.name, equals('Linux'));
      expect(PlatformType.unknown.name, equals('Unknown'));
    });

    test('should check native code support', () {
      expect(PlatformType.ios.supportsNativeCode, isTrue);
      expect(PlatformType.android.supportsNativeCode, isTrue);
      expect(PlatformType.web.supportsNativeCode, isFalse);
      expect(PlatformType.windows.supportsNativeCode, isTrue);
      expect(PlatformType.macos.supportsNativeCode, isTrue);
      expect(PlatformType.linux.supportsNativeCode, isTrue);
      expect(PlatformType.unknown.supportsNativeCode, isFalse);
    });

    test('should check WASM support', () {
      expect(PlatformType.ios.supportsWasm, isFalse);
      expect(PlatformType.android.supportsWasm, isFalse);
      expect(PlatformType.web.supportsWasm, isTrue);
      expect(PlatformType.windows.supportsWasm, isFalse);
      expect(PlatformType.macos.supportsWasm, isFalse);
      expect(PlatformType.linux.supportsWasm, isFalse);
      expect(PlatformType.unknown.supportsWasm, isFalse);
    });
  });
}
