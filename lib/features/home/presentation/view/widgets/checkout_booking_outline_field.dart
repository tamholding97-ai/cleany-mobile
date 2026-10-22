import 'package:Cleany/config/app_font.dart';
import 'package:flutter/material.dart';

/// Filled, borderless checkout fields with label above the box (reference UI).
class CheckoutBookingOutlineField extends StatefulWidget {
  const CheckoutBookingOutlineField({
    super.key,
    required this.controller,
    required this.labelText,
    this.hintText,
    this.errorText,
    this.onChanged,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType = TextInputType.text,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final String? errorText;
  final VoidCallback? onChanged;
  final int maxLines;
  final int? minLines;
  final TextInputType keyboardType;
  final IconData? suffixIcon;

  @override
  State<CheckoutBookingOutlineField> createState() =>
      _CheckoutBookingOutlineFieldState();
}

class _CheckoutBookingOutlineFieldState extends State<CheckoutBookingOutlineField> {
  static const double _radius = 18;
  static const Color _fillColor = Color(0xFFF4F7F9);
  /// Light sky-blue for location icon (matches reference).
  static const Color _suffixIconColor = Color(0xFF7EB6EB);

  static OutlineInputBorder _shape([Color? side, double w = 0]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: side == null || w == 0
            ? BorderSide.none
            : BorderSide(color: side, width: w),
      );

  @override
  Widget build(BuildContext context) {
    final hasError =
        widget.errorText != null && widget.errorText!.trim().isNotEmpty;

    final hintStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: Colors.grey.shade500,
    );

    final Widget? suffix = widget.suffixIcon == null
        ? null
        : Icon(
            widget.suffixIcon,
            size: 24,
            color: _suffixIconColor,
          );

    final deco = InputDecoration(
      hintText: widget.hintText,
      hintStyle: hintStyle,
      isDense: false,
      filled: true,
      fillColor: _fillColor,
      contentPadding: EdgeInsets.fromLTRB(
        18,
        widget.maxLines > 1 ? 18 : 16,
        widget.suffixIcon != null ? 12 : 18,
        widget.maxLines > 1 ? 18 : 16,
      ),
      suffixIcon: suffix,
      suffixIconConstraints: widget.suffixIcon != null
          ? const BoxConstraints(minWidth: 48, minHeight: 48)
          : null,
      border: hasError ? _shape(Colors.red.shade300, 1) : _shape(),
      enabledBorder: hasError ? _shape(Colors.red.shade300, 1) : _shape(),
      focusedBorder:
          hasError ? _shape(Colors.red.shade400, 1.5) : _shape(),
      errorBorder: _shape(Colors.red.shade300, 1),
      focusedErrorBorder: _shape(Colors.red.shade400, 1.5),
      errorStyle: const TextStyle(height: 0, fontSize: 0),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.labelText,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: widget.controller,
          minLines: widget.minLines,
          maxLines: widget.maxLines,
          keyboardType: widget.keyboardType,
          textInputAction: widget.maxLines > 1
              ? TextInputAction.newline
              : TextInputAction.done,
          style: AppFont.textFiled.copyWith(
            fontSize: 15,
            color: const Color(0xFF1F2937),
          ),
          textAlignVertical: widget.maxLines > 1
              ? TextAlignVertical.top
              : TextAlignVertical.center,
          decoration: deco,
          onChanged: widget.onChanged != null ? (_) => widget.onChanged!() : null,
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            widget.errorText!.trim(),
            style: TextStyle(
              fontSize: 12,
              height: 1.25,
              color: Colors.red.shade700,
            ),
          ),
        ],
      ],
    );
  }
}
