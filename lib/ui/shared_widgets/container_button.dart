import 'package:flutter/material.dart';
import 'package:Cleany/config/app_color.dart';

class ContainerButton extends StatelessWidget {
  final void Function()? onTap;
  final Widget? widget;
  final IconData? icon;
  final double? size;
  final double? radius;
  final Color? color;
  final Color? iconColor;
  final bool isCircle;
  final bool isValidOrLoading;

  const ContainerButton({
    super.key,
    this.onTap,
    this.icon,
    this.size,
    this.color,
    this.widget,
    this.radius,
    this.iconColor,
    this.isCircle = false,
    this.isValidOrLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isValidOrLoading ? () {} : onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(isCircle ? 100 : radius ?? 8),
        child: Container(
          height: size ?? 40,
          width: size ?? 40,
          decoration: BoxDecoration(
              color: isValidOrLoading
                  ? (color ?? Colors.green.withAlpha(51)).withAlpha(100)
                  : (color ?? AppColor.grey1.withAlpha(100)),
              borderRadius: BorderRadius.circular(isCircle ? 100 : radius ?? 8),
              border: Border.all(
                  color: color == Colors.transparent
                      ? AppColor.primary.withAlpha(128)
                      : color ?? Colors.green.withAlpha(51))),
          child: Center(
              child: widget ??
                  Icon(
                    icon,
                    size: size != null ? size! * .5 : 20,
                    color: iconColor ?? AppColor.black,
                  )),
        ),
      ),
    );
  }
}
