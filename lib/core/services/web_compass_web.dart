import 'dart:js_interop';

@JS('requestQiblaCompass')
external void _requestQiblaCompass();

@JS('getQiblaHeading')
external double _getQiblaHeading();

void requestCompassPermission() {
  try {
    _requestQiblaCompass();
  } catch (_) {}
}

double? readCompassHeading() {
  try {
    final val = _getQiblaHeading();
    return val < 0 ? null : val;
  } catch (_) {
    return null;
  }
}
