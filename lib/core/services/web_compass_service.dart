import 'web_compass_stub.dart'
    if (dart.library.js_interop) 'web_compass_web.dart' as impl;

class WebCompassService {
  static void requestPermission() => impl.requestCompassPermission();
  static double? getHeading() => impl.readCompassHeading();
}
