/// Canonical module keys used for role-based permissions and navigation.
class AppModules {
  AppModules._();

  static const String dashboard = 'dashboard';
  static const String products = 'products';
  static const String categories = 'categories';
  static const String warehouse = 'warehouse';
  static const String stockMovements = 'stock_movements';
  static const String sales = 'sales';
  static const String customers = 'customers';
  static const String customerCredits = 'customer_credits';
  static const String payments = 'payments';
  static const String reports = 'reports';
  static const String notifications = 'notifications';
  static const String userManagement = 'user_management';
  static const String workers = 'workers';
  static const String settings = 'settings';

  static const List<String> all = <String>[
    dashboard,
    products,
    categories,
    warehouse,
    stockMovements,
    sales,
    customers,
    customerCredits,
    payments,
    reports,
    notifications,
    userManagement,
    workers,
    settings,
  ];
}
