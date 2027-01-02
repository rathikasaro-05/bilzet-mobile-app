import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/welcome_screen.dart';
import '../../features/dashboard/screens/temporary_dashboard_screen.dart';
import '../../features/inventory/screens/add_product_screen.dart';
import '../../features/inventory/screens/edit_product_screen.dart';
import '../../features/inventory/screens/product_details_screen.dart';
import '../../features/inventory/screens/product_list_screen.dart';
import '../../features/inventory/screens/stock_movement_screen.dart';
import '../../features/onboarding/screens/business_address_screen.dart';
import '../../features/onboarding/screens/business_info_screen.dart';
import '../../features/onboarding/screens/business_type_screen.dart';
import '../../features/onboarding/screens/gst_details_screen.dart';
import '../../features/onboarding/screens/start_free_trial_screen.dart';
import '../../features/purchases/screens/add_supplier_screen.dart';
import '../../features/purchases/screens/edit_supplier_screen.dart';
import '../../features/purchases/screens/new_purchase_screen.dart';
import '../../features/purchases/screens/purchase_details_screen.dart';
import '../../features/purchases/screens/purchase_list_screen.dart';
import '../../features/purchases/screens/supplier_details_screen.dart';
import '../../features/purchases/screens/supplier_list_screen.dart';
import 'app_routes.dart';

/// GoRouter configuration for the whole BILZET app.
///
/// Using one router keeps every screen reachable by URL (deep links, web,
/// and `context.go` / `context.push` / `context.pop` from any widget).
/// Inventory routes are added here as their screens are implemented.
abstract final class AppRouter {
  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: AppRoutes.welcome,
      routes: [
        GoRoute(path: AppRoutes.welcome, builder: (_, _) => const WelcomeScreen()),
        GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
        GoRoute(
          path: AppRoutes.register,
          builder: (_, _) => const RegisterScreen(),
        ),
        GoRoute(path: AppRoutes.otp, builder: (_, _) => const OtpScreen()),
        GoRoute(
          path: AppRoutes.businessInfo,
          builder: (_, _) => const BusinessInfoScreen(),
        ),
        GoRoute(
          path: AppRoutes.businessType,
          builder: (_, _) => const BusinessTypeScreen(),
        ),
        GoRoute(
          path: AppRoutes.businessAddress,
          builder: (_, _) => const BusinessAddressScreen(),
        ),
        GoRoute(
          path: AppRoutes.gstDetails,
          builder: (_, _) => const GstDetailsScreen(),
        ),
        GoRoute(
          path: AppRoutes.freeTrial,
          builder: (_, _) => const StartFreeTrialScreen(),
        ),
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (_, _) => const TemporaryDashboardScreen(),
        ),
        // Products & Inventory (static /add comes before later /:id routes).
        GoRoute(
          path: AppRoutes.products,
          builder: (_, _) => const ProductListScreen(),
        ),
        GoRoute(
          path: AppRoutes.addProduct,
          builder: (_, _) => const AddProductScreen(),
        ),
        GoRoute(
          path: AppRoutes.editProduct,
          builder: (context, state) => EditProductScreen(
            id: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: AppRoutes.productDetails,
          builder: (context, state) => ProductDetailsScreen(
            id: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: AppRoutes.stockIn,
          builder: (context, state) => StockMovementScreen(
            id: state.pathParameters['id']!,
            mode: StockMovementMode.stockIn,
          ),
        ),
        GoRoute(
          path: AppRoutes.stockOut,
          builder: (context, state) => StockMovementScreen(
            id: state.pathParameters['id']!,
            mode: StockMovementMode.stockOut,
          ),
        ),
        // Suppliers & Purchases (static paths come before /:id paths).
        GoRoute(
          path: AppRoutes.suppliers,
          builder: (_, _) => const SupplierListScreen(),
        ),
        GoRoute(
          path: AppRoutes.addSupplier,
          builder: (_, _) => const AddSupplierScreen(),
        ),
        GoRoute(
          path: AppRoutes.editSupplier,
          builder: (context, state) => EditSupplierScreen(
            id: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: AppRoutes.supplierDetails,
          builder: (context, state) => SupplierDetailsScreen(
            id: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: AppRoutes.purchases,
          builder: (_, _) => const PurchaseListScreen(),
        ),
        GoRoute(
          path: AppRoutes.newPurchase,
          builder: (_, _) => const NewPurchaseScreen(),
        ),
        GoRoute(
          path: AppRoutes.purchaseDetails,
          builder: (context, state) => PurchaseDetailsScreen(
            id: state.pathParameters['id']!,
          ),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Page not found')),
        body: Center(
          child: Text('No route for ${state.uri}'),
        ),
      ),
    );
  }
}
