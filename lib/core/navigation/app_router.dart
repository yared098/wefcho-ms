import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/setup_wizard_page.dart';
import '../../features/auth/presentation/pages/user_management_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/inventory/presentation/pages/categories_page.dart';
import '../../features/inventory/presentation/pages/products_page.dart';
import '../../features/inventory/presentation/pages/stock_movements_page.dart';
import '../../features/inventory/presentation/pages/warehouse_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';
import '../../features/sales/presentation/pages/customer_hub_page.dart';
import '../../features/sales/presentation/pages/payments_page.dart';
import '../../features/sales/presentation/pages/sales_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/workers/presentation/pages/workers_page.dart';
import '../../features/workers/presentation/pages/people_page.dart';
import '../di/service_locator.dart';
import '../widgets/desktop_shell.dart';
import 'app_routes.dart';

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Application router with auth/setup redirects and persistent [DesktopShell].
class AppRouter {
  AppRouter._();

  static final AuthCubit _authCubit = sl<AuthCubit>();

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.dashboard,
    refreshListenable: _GoRouterRefreshStream(_authCubit.stream),
    redirect: (BuildContext context, GoRouterState state) {
      final AuthState authState = _authCubit.state;
      final String loc = state.matchedLocation;

      if (authState is AuthNeedsSetup) {
        return loc == AppRoutes.setup ? null : AppRoutes.setup;
      }
      if (authState is AuthUnauthenticated) {
        return loc == AppRoutes.login ? null : AppRoutes.login;
      }
      if (authState is AuthAuthenticated) {
        if (loc == AppRoutes.setup || loc == AppRoutes.login) {
          return AppRoutes.dashboard;
        }
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.setup,
        builder: (context, state) => const SetupWizardPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) {
          final AuthState authState = _authCubit.state;
          if (authState is AuthUnauthenticated) {
            return LoginPage(settings: authState.settings);
          }
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
      ),
      ShellRoute(
        builder: (BuildContext context, GoRouterState state, Widget child) {
          return DesktopShell(
            currentLocation: state.uri.toString(),
            child: child,
          );
        },
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: AppRoutes.products,
            builder: (context, state) => const ProductsPage(),
          ),
          GoRoute(
            path: AppRoutes.categories,
            builder: (context, state) => const CategoriesPage(),
          ),
          GoRoute(
            path: AppRoutes.warehouse,
            builder: (context, state) => const WarehousePage(),
          ),
          GoRoute(
            path: AppRoutes.stockMovements,
            builder: (context, state) => const StockMovementsPage(),
          ),
          GoRoute(
            path: AppRoutes.sales,
            builder: (context, state) => const SalesPage(),
          ),
          GoRoute(
            path: AppRoutes.customers,
            builder: (context, state) => CustomerHubPage(
              initialCreditsTab: state.uri.queryParameters['tab'] == 'credits',
            ),
          ),
          GoRoute(
            path: AppRoutes.customerCredits,
            redirect: (context, state) => '${AppRoutes.customers}?tab=credits',
          ),
          GoRoute(
            path: AppRoutes.payments,
            builder: (context, state) => const PaymentsPage(),
          ),
          GoRoute(
            path: AppRoutes.reports,
            builder: (context, state) => const ReportsPage(),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            builder: (context, state) => const NotificationsPage(),
          ),
          GoRoute(
            path: AppRoutes.userManagement,
            builder: (context, state) => const UserManagementPage(),
          ),
          GoRoute(
            path: AppRoutes.workers,
            builder: (context, state) => const WorkersPage(),
          ),
          GoRoute(
            path: AppRoutes.people,
            builder: (context, state) => const PeoplePage(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
    ],
  );
}
