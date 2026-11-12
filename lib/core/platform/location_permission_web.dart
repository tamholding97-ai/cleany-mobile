import 'dart:js_interop';

@JS('navigator.permissions')
external _Permissions? get _permissions;

extension type _Permissions._(JSObject _) implements JSObject {
  external JSPromise<_Status> query(JSAny descriptor);
}

extension type _Status._(JSObject _) implements JSObject {
  external String get state;
  external set onchange(JSFunction? listener);
}

/// Calls [onChange] whenever the site's location permission changes
/// (granted or not). Returns how to stop. Browsers without the
/// Permissions API: nothing (the in-app button still asks).
void Function() watchLocationPermission(void Function(bool granted) onChange) {
  final permissions = _permissions;
  if (permissions == null) return () {};
  _Status? status;
  var stopped = false;
  permissions
      .query({'name': 'geolocation'}.jsify()!)
      .toDart
      .then((s) {
        if (stopped) return;
        status = s
          ..onchange = (JSAny? _) {
            if (!stopped) onChange(s.state == 'granted');
          }.toJS;
      })
      .catchError((Object _) {});
  return () {
    stopped = true;
    status?.onchange = null;
  };
}
