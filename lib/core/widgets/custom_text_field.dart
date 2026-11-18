import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../resources/color_manager.dart';
import '../resources/styles_manager.dart';

/// A reusable, themed text field.
///
/// Supports an optional label, prefix/suffix icons, password visibility
/// toggle, input formatters, custom text direction and consistent
/// focus / error states.
class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final String? label;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final IconData? prefixIcon;
  final Color? prefixIconColor;
  final Widget? suffixIcon;
  final bool isPassword;
  final bool enabled;
  final bool readOnly;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final TextDirection? textDirection;
  final TextAlign textAlign;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;
  final VoidCallback? onTap;
  final Color fillColor;
  final Color accentColor;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.label,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.prefixIcon,
    this.prefixIconColor,
    this.suffixIcon,
    this.isPassword = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
    this.textDirection,
    this.textAlign = TextAlign.start,
    this.focusNode,
    this.autofillHints,
    this.onTap,
    this.fillColor = const Color(0xFFF4F7F5),
    this.accentColor = ColorManager.gradientDark,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  static const Color _textColor = Color(0xFF1B2B24);
  static const Color _hintColor = Color(0xFF9AA7A0);
  static const Color _borderColor = Color(0xFFE1E8E4);

  late bool _obscure = widget.isPassword;

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget? _buildSuffix() {
    if (widget.isPassword) {
      return IconButton(
        splashRadius: 20.r,
        icon: Icon(
          _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
          color: _hintColor,
          size: 22.sp,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      );
    }
    return widget.suffixIcon;
  }

  @override
  Widget build(BuildContext context) {
    final textField = TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textAlign: widget.textAlign,
      textDirection: widget.textDirection,
      obscureText: _obscure,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      maxLength: widget.maxLength,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      onTap: widget.onTap,
      validator: widget.validator,
      cursorColor: widget.accentColor,
      style: getMediumStyle(fontSize: 16, color: _textColor),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: getRegularStyle(fontSize: 15, color: _hintColor),
        counterText: '',
        filled: true,
        fillColor: widget.enabled
            ? widget.fillColor
            : widget.fillColor.withValues(alpha: 0.6),
        prefixIcon: widget.prefixIcon != null
            ? Icon(
                widget.prefixIcon,
                color: widget.prefixIconColor ?? widget.accentColor,
                size: 22.sp,
              )
            : null,
        suffixIcon: _buildSuffix(),
        contentPadding: EdgeInsets.symmetric(
          vertical: 18.h,
          horizontal: 16.w,
        ),
        border: _border(_borderColor),
        enabledBorder: _border(_borderColor),
        disabledBorder: _border(_borderColor.withValues(alpha: 0.6)),
        focusedBorder: _border(widget.accentColor, width: 1.6),
        errorBorder: _border(ColorManager.error),
        focusedErrorBorder: _border(ColorManager.error, width: 1.6),
        errorStyle: getRegularStyle(fontSize: 12, color: ColorManager.error),
      ),
    );

    // Cursor, selection handles and selection highlight share the accent color.
    final field = Theme(
      data: Theme.of(context).copyWith(
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: widget.accentColor,
          selectionHandleColor: widget.accentColor,
          selectionColor: widget.accentColor.withValues(alpha: 0.25),
        ),
      ),
      child: textField,
    );

    if (widget.label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label!,
          style: getBoldStyle(fontSize: 14, color: _textColor),
        ),
        SizedBox(height: 8.h),
        field,
      ],
    );
  }
}
