import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

// Re-exported so existing `import 'package:bilzet_mobile_app/app.dart';`
// statements can still use AppRoutes.
export 'core/router/app_routes.dart';

/// Root widget of the BILZET application.
///
/// Pass a custom [router] in widget tests so each test starts with a clean
/// navigation stack.
class BilzetApp extends StatefulWidget {
  const BilzetApp({super.key, this.router});

  final GoRouter? router;

  @override
  State<BilzetApp> createState() => _BilzetAppState();
}

class _BilzetAppState extends State<BilzetApp> {
  late final GoRouter _router = widget.router ?? AppRouter.createRouter();

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'BILZET',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
