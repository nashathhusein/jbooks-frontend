import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';

/// Supported visual variants for [AppButton].
enum ButtonVariant {
  primary,
  secondary,
  danger,
  outline,
  ghost,
}

/// Reusable button component styled with [AppColors].
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = _styleForVariant(variant);
    final child = icon == null
        ? Text(
            label,
            overflow: TextOverflow.ellipsis,
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    return TextButton(
      onPressed: onPressed,
      style: style,
      child: child,
    );
  }

  ButtonStyle _styleForVariant(ButtonVariant variant) {
    final (
      Color background,
      Color foreground,
      Color border,
      Color hoverBackground,
    ) = switch (variant) {
      ButtonVariant.primary => (
          AppColors.brandPrimary,
          AppColors.white,
          AppColors.brandPrimary,
          AppColors.brandPrimaryHover,
        ),
      ButtonVariant.secondary => (
          AppColors.white,
          AppColors.slate700,
          AppColors.slate200,
          AppColors.slate50,
        ),
      ButtonVariant.danger => (
          AppColors.danger,
          AppColors.white,
          AppColors.danger,
          AppColors.dangerHover,
        ),
      ButtonVariant.outline => (
          Colors.transparent,
          AppColors.slate500,
          AppColors.slate200,
          AppColors.slate50,
        ),
      ButtonVariant.ghost => (
          Colors.transparent,
          AppColors.slate400,
          Colors.transparent,
          AppColors.slate50,
        ),
    };

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)) {
          return hoverBackground;
        }
        return background;
      }),
      foregroundColor: WidgetStatePropertyAll(foreground),
      overlayColor: WidgetStatePropertyAll(
        hoverBackground.withValues(alpha: 0.12),
      ),
      side: WidgetStatePropertyAll(
        BorderSide(color: border, width: 1),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      ),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }
}
