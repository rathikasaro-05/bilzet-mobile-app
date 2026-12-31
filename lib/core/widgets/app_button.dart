import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum AppButtonVariant { filled, outlined, text }

/// Reusable rounded button used across all BILZET screens.
///
/// Pass `onPressed: null` to disable it, or `isLoading: true` to show a spinner
/// while a mock operation (like OTP verification) is running.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.filled,
    this.icon,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final IconData? icon;
  final double height;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: variant == AppButtonVariant.filled
                  ? AppColors.white
                  : AppColors.blue,
            ),
          ),
          const SizedBox(width: 10),
        ] else if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    if (variant == AppButtonVariant.text) {
      return SizedBox(
        width: double.infinity,
        height: height,
        child: TextButton(
          onPressed: _enabled ? onPressed : null,
          child: content,
        ),
      );
    }

    final isFilled = variant == AppButtonVariant.filled;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: _enabled ? onPressed : null,
        style: isFilled
            ? null
            : ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.blue,
                side: const BorderSide(color: AppColors.blue, width: 1.4),
              ),
        child: content,
      ),
    );
  }
}
