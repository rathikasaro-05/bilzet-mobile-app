import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Official BILZET logo from the brand design.
///
/// The design is a gradient teal-to-navy mark next to a heavy geometric
/// "BILZET" wordmark (with a teal accent on the middle bar of the E).
/// Transparent PNGs live in `assets/images/` so the exact letterforms and
/// gradient are preserved at every screen size:
/// - `bilzet_logo.png`       — full colour logo, for light backgrounds
/// - `bilzet_logo_white.png` — white version, for dark navy backgrounds
/// - `bilzet_mark.png`       — icon only, for small square slots
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.height = 32,
    this.white = false,
    this.markOnly = false,
  });

  /// Height of the logo. Width follows the image's natural aspect ratio.
  final double height;

  /// Use the white version on dark navy / coloured backgrounds.
  final bool white;

  /// Show only the gradient icon (useful for compact app bars).
  final bool markOnly;

  String get _asset {
    if (markOnly) return 'assets/images/bilzet_mark.png';
    return white
        ? 'assets/images/bilzet_logo_white.png'
        : 'assets/images/bilzet_logo.png';
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      _asset,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'BILZET',
      errorBuilder: (_, _, _) => Text(
        markOnly ? 'B' : 'BILZET',
        style: TextStyle(
          color: white ? AppColors.white : AppColors.brandNavy,
          fontSize: height * 0.9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
