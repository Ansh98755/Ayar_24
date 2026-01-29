import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AyarTextField extends StatelessWidget {
  const AyarTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.prefix,
    this.suffix,
    this.errorText,
    this.onChanged,
    this.focusNode,
    this.enabled = true,
    this.isPhone = false,
    this.maxLength,
    this.textInputAction,
    this.keyboardType,
    this.textAlign,
    this.obscureText = false,
    this.inputFormatters,
    this.backgroundColor,
    this.borderless = false,
    this.textStyle,
  });

  final TextEditingController controller;
  final String? hintText;
  final Widget? prefix;
  final Widget? suffix;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  final bool enabled;
  final bool isPhone;
  final int? maxLength;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final TextAlign? textAlign;
  final bool obscureText;
  final List<TextInputFormatter>? inputFormatters;
  final Color? backgroundColor;
  final bool borderless;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    final effectiveFormatters = <TextInputFormatter>[
      if (isPhone) FilteringTextInputFormatter.digitsOnly,
      ...(inputFormatters ?? const <TextInputFormatter>[]),
    ];

    // Automatically set maxLength to 8 for phone fields if not explicitly provided
    final effectiveMaxLength = maxLength ?? (isPhone ? 8 : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          obscureText: obscureText,
          onChanged: onChanged,
          maxLength: effectiveMaxLength,
          keyboardType: isPhone ? TextInputType.phone : keyboardType,
          textInputAction: textInputAction,
          inputFormatters: effectiveFormatters,
          textAlign: textAlign ?? TextAlign.start,
          style: (textStyle ?? AyarTheme.body).copyWith(
            color: enabled ? AyarTheme.textPrimary : AyarTheme.textSecondary,
            fontSize:
                (textStyle?.fontSize ??
                    21.sp), // Increased from default to 18.sp for better visibility
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: hintText,
            hintStyle: AyarTheme.hint.copyWith(
              fontSize: 20.sp, // Increased hint text size for better visibility
              color:
                  AyarTheme.hint.color?.withOpacity(0.5) ??
                  const Color(
                    0xFF9E9E9E,
                  ).withOpacity(0.5), // Make hint text more faded
            ),
            filled: true,
            fillColor: backgroundColor ?? AyarTheme.surface,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 18.w,
              vertical: 16.h,
            ), // Responsive padding
            prefixIcon:
                prefix == null
                    ? null
                    : Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: textDirection == TextDirection.rtl ? 8 : 12,
                        end: textDirection == TextDirection.rtl ? 12 : 8,
                      ),
                      child: prefix,
                    ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            suffixIcon:
                suffix == null
                    ? null
                    : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: suffix,
                    ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            enabledBorder:
                borderless
                    ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.transparent),
                    )
                    : OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AyarTheme.outline.withOpacity(0.4),
                      ),
                    ),
            focusedBorder:
                borderless
                    ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.transparent),
                    )
                    : OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AyarTheme.gold,
                        width: 1.4,
                      ),
                    ),
            disabledBorder:
                borderless
                    ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.transparent),
                    )
                    : OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AyarTheme.outline.withOpacity(0.2),
                      ),
                    ),
            errorText: errorText,
            errorStyle: AyarTheme.hint.copyWith(
              color: AyarTheme.warning,
              fontSize:
                  18.sp, // Increased error text size for better visibility
            ),
          ),
        ),
      ],
    );
  }
}
