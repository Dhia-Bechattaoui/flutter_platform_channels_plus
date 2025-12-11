// Stub file for non-web platforms
// This file provides stub implementations when dart:html and dart:js are not
// available

/// Stub library that mimics dart:html interface
class HtmlStub {
  WindowStub get window => WindowStub();

  // CanvasElement factory matching dart:html constructor naming.
  CanvasElementStub Function() get canvasElement => CanvasElementStub.new;
}

/// Stub for html.window
class WindowStub {
  NavigatorStub get navigator => NavigatorStub();
  ScreenStub? get screen => null;
}

/// Stub for html.navigator
class NavigatorStub {
  String get userAgent => 'Unknown';
  String get language => 'en-US';
  bool get onLine => true;
  dynamic get serviceWorker => null;
}

/// Stub for html.screen
class ScreenStub {
  int? get width => null;
  int? get height => null;
}

/// Stub for html.CanvasElement
class CanvasElementStub {
  dynamic getContext3d() => null;
}

/// Stub library that mimics dart:js interface
class JsStub {
  JsContextStub get context => JsContextStub();
}

/// Stub for js.context
class JsContextStub {
  bool hasProperty(final String name) => false;
}

/// Stub html instance (mimics dart:html library)
final html = HtmlStub();

/// Stub js instance (mimics dart:js library)
final js = JsStub();
