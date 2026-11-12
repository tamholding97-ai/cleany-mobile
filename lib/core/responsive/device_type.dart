import 'breakpoints.dart';

enum DeviceType {
  mobile,
  tablet,
  desktop;

  static DeviceType fromWidth(double width) {
    if (width < Breakpoints.mobile) return DeviceType.mobile;
    if (width < Breakpoints.tablet) return DeviceType.tablet;
    return DeviceType.desktop;
  }
}
