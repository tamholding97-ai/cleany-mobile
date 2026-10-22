import 'package:Cleany/config/app_font.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../helper/responsive.dart';

class CustomOTP extends StatelessWidget {
  const CustomOTP({
    super.key,
    this.onCompleted,
    this.onChanged,
    this.controller,
  });

  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    responsiveInit(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: PinCodeTextField(
        controller: controller,
        length: 6,
        obscureText: false,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        keyboardType: TextInputType.number,
        animationType: AnimationType.fade,
        backgroundColor: Colors.transparent,
        // Light OTP cells use a pale fill; near-white digits were invisible.
        textStyle: AppFont.font18W700Black,
        pastedTextStyle: AppFont.font18W700Black,
        enableActiveFill: true,
        pinTheme: PinTheme(
          borderRadius: BorderRadius.circular(20),
          shape: PinCodeFieldShape.underline,
          selectedFillColor: Colors.transparent,
          inactiveFillColor: Colors.transparent,
          activeFillColor: AppColor.cardColor,
          activeColor: AppColor.primary,
          inactiveColor: AppColor.grey2,
          selectedColor: AppColor.primary,
          fieldWidth: 50,
          fieldHeight: 60,
          borderWidth: 0,
        ),
        onCompleted: onCompleted,
        onChanged: onChanged,
        appContext: context,
      ),
    );
  }
}
