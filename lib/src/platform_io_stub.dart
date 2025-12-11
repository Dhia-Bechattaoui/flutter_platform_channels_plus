// Stub file for web platform - dart:io is not available on web.
// Provides minimal instance-based API to satisfy lint rules.

class Platform {
  const Platform();

  static const Platform _instance = Platform();

  static bool get isAndroid => _instance.isAndroidInstance;
  static bool get isIOS => _instance.isIOSInstance;
  static bool get isWindows => _instance.isWindowsInstance;
  static bool get isMacOS => _instance.isMacOSInstance;
  static bool get isLinux => _instance.isLinuxInstance;

  bool get isAndroidInstance => false;
  bool get isIOSInstance => false;
  bool get isWindowsInstance => false;
  bool get isMacOSInstance => false;
  bool get isLinuxInstance => false;
}
