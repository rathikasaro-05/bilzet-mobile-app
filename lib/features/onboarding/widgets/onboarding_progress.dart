import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Shared header for all 5 onboarding steps: Back button, "Step X of 5",
/// screen title, and a 5-segment progress bar.
class OnboardingProgress extends StatelessWidget {
  const OnboardingProgress({
    super.key,
    required this.step,
    required this.title,
    this.onBack,
  });

  /// 1-based step number (1 to 5).
  final int step;
  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (onBack != null)
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back, color: AppColors.primary),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
              ),
            const SizedBox(width: 4),
            Text(
              'Step $step of 5',
              style: const TextStyle(
                color: AppColors.blue,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (int i = 1; i <= 5; i++) ...[
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: i < step
                        ? AppColors.success
                        : i == step
                            ? AppColors.blue
                            : AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              if (i < 5) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 24),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}
