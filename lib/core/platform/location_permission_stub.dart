/// Not the web: the app itself asks for location. Returns how to stop.
void Function() watchLocationPermission(void Function(bool granted) onChange) =>
    () {};
