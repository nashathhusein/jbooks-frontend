import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';

/// Shared label widget supporting trailing mandatory `*` styling.
class InputFieldLabel extends StatelessWidget {
  const InputFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final baseStyle = Theme.of(context).textTheme.labelMedium
        ?.copyWith(fontWeight: FontWeight.w600, color: AppColors.slate700);

    if (text.endsWith('*')) {
      final prefix = text.substring(0, text.length - 1);
      return RichText(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        text: TextSpan(
          text: prefix,
          style: baseStyle,
          children: [
            TextSpan(
              text: '*',
              style: baseStyle?.copyWith(color: AppColors.danger),
            ),
          ],
        ),
      );
    }

    return Text(
      text,
      style: baseStyle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Reusable text input field with an optional label on top and consistent
/// [AppColors] borders and 10.0 border radius.
class AppTextInput extends StatelessWidget {
  const AppTextInput({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.readOnly = false,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final bool readOnly;
  final bool obscureText;
  final int maxLines;
  final int? minLines;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  static OutlineInputBorder _border(Color color, {double width = 1.0}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.0),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          InputFieldLabel(label!),
          const SizedBox(height: 6),
        ],
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          readOnly: readOnly,
          obscureText: obscureText,
          maxLines: obscureText ? 1 : maxLines,
          minLines: obscureText ? null : minLines,
          textAlignVertical: maxLines > 1 ? TextAlignVertical.top : null,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          onChanged: onChanged,
          style: const TextStyle(color: AppColors.slate800, fontSize: 14),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: AppColors.slate400, fontSize: 14),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: readOnly ? AppColors.slate50 : AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            border: _border(AppColors.slate200),
            enabledBorder: _border(AppColors.slate200),
            focusedBorder: _border(AppColors.brandPrimary, width: 1.6),
            errorBorder: _border(AppColors.danger),
            focusedErrorBorder: _border(AppColors.danger, width: 1.6),
          ),
        ),
      ],
    );
  }
}
