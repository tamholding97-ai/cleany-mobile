/// The browser's location permission, as it changes ([watchLocationPermission])
/// — so a page that's open finds out when location is allowed in the
/// browser's own settings (or another tab). Nothing elsewhere: phones
/// ask in the app.
library;

export 'location_permission_stub.dart'
    if (dart.library.js_interop) 'location_permission_web.dart';
