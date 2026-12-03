import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';
import 'app_text_input.dart';

/// Reusable dropdown select box matching [AppTextInput] height, label-on-top
/// layout, 10.0 border radius, and [AppColors] borders.
class AppDropdownInput<T> extends StatelessWidget {
  const AppDropdownInput({
    super.key,
    this.dropdownKey,
    required this.label,
    required this.hintText,
    required this.value,
    required this.items,
    required this.onChanged,
    this.validator,
  });

  final Key? dropdownKey;
  final String label;
  final String hintText;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;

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
        InputFieldLabel(label),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          key: dropdownKey,
          initialValue: value,
          isExpanded: true,
          hint: Text(
            hintText,
            style: const TextStyle(color: AppColors.slate400, fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
          style: const TextStyle(color: AppColors.slate800, fontSize: 14),
          items: items,
          onChanged: onChanged,
          validator: validator,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.white,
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
