/// Central list of route paths.
///
/// Keeping them in one place avoids typos when navigating between screens.
/// The existing auth/onboarding paths are unchanged by the GoRouter migration.
abstract final class AppRoutes {
  static const String welcome = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';
  static const String businessInfo = '/onboarding/business-info';
  static const String businessType = '/onboarding/business-type';
  static const String businessAddress = '/onboarding/business-address';
  static const String gstDetails = '/onboarding/gst-details';
  static const String freeTrial = '/onboarding/free-trial';
  static const String dashboard = '/dashboard';

  // Products & Inventory module.
  static const String products = '/products';
  static const String addProduct = '/products/add';
  static const String productDetails = '/products/:id';
  static const String editProduct = '/products/:id/edit';
  static const String stockIn = '/products/:id/stock-in';
  static const String stockOut = '/products/:id/stock-out';

  /// Helper for building a concrete path for one product.
  static String productPath(String id, [String suffix = '']) =>
      '/products/$id$suffix';

  // Suppliers & Purchases module.
  static const String suppliers = '/suppliers';
  static const String addSupplier = '/suppliers/add';
  static const String supplierDetails = '/suppliers/:id';
  static const String editSupplier = '/suppliers/:id/edit';
  static const String purchases = '/purchases';
  static const String newPurchase = '/purchases/new';
  static const String purchaseDetails = '/purchases/:id';

  /// Helper for building a concrete path for one supplier.
  static String supplierPath(String id, [String suffix = '']) =>
      '/suppliers/$id$suffix';

  /// Helper for building a concrete path for one purchase.
  static String purchasePath(String id) => '/purchases/$id';
}
