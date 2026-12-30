import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Common page container used by every BILZET screen.
///
/// - Adds SafeArea so content never hides behind the status bar or notch.
/// - Uses SingleChildScrollView so small phones can scroll when the keyboard opens.
/// - Caps width at 480px so the app still looks like a mobile screen on
///   tablets, desktop, and Chrome (responsive layout).
class AppScreen extends StatelessWidget {
  const AppScreen({
    super.key,
    required this.child,
    this.appBar,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    this.backgroundColor,
  });

  final Widget child;
  final AppBar? appBar;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? AppColors.lightBackground,
      appBar: appBar,
      body: appBar == null
          ? SafeArea(child: _content(context))
          : _content(context),
    );
  }

  Widget _content(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 480,
                minHeight: constraints.maxHeight,
              ),
              child: Padding(padding: padding, child: child),
            ),
          ),
        );
      },
    );
  }
}
