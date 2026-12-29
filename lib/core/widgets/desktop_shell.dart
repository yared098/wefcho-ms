import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/auth/presentation/widgets/change_password_dialog.dart';
import '../../l10n/app_localizations.dart';
import '../constants/app_modules.dart';
import '../navigation/app_routes.dart';
import 'app_logo.dart';

class _NavItem {
  const _NavItem({
    required this.route,
    required this.moduleKey,
    required this.icon,
    required this.labelBuilder,
  });

  final String route;
  final String moduleKey;
  final IconData icon;
  final String Function(AppLocalizations l10n) labelBuilder;
}

/// Persistent desktop shell with sidebar navigation and top bar.
class DesktopShell extends StatelessWidget {
  const DesktopShell({
    required this.child,
    required this.currentLocation,
    super.key,
  });

  final Widget child;
  final String currentLocation;

  static final List<_NavItem> _items = <_NavItem>[
    _NavItem(
      route: AppRoutes.dashboard,
      moduleKey: AppModules.dashboard,
      icon: Icons.dashboard_outlined,
      labelBuilder: (l) => l.navDashboard,
    ),
    _NavItem(
      route: AppRoutes.products,
      moduleKey: AppModules.products,
      icon: Icons.inventory_2_outlined,
      labelBuilder: (l) => l.navProducts,
    ),
    _NavItem(
      route: AppRoutes.categories,
      moduleKey: AppModules.categories,
      icon: Icons.category_outlined,
      labelBuilder: (l) => l.navCategories,
    ),
    _NavItem(
      route: AppRoutes.warehouse,
      moduleKey: AppModules.warehouse,
      icon: Icons.warehouse_outlined,
      labelBuilder: (l) => l.navWarehouse,
    ),
    _NavItem(
      route: AppRoutes.stockMovements,
      moduleKey: AppModules.stockMovements,
      icon: Icons.swap_vert_outlined,
      labelBuilder: (l) => l.navStockMovements,
    ),
    _NavItem(
      route: AppRoutes.sales,
      moduleKey: AppModules.sales,
      icon: Icons.point_of_sale_outlined,
      labelBuilder: (l) => l.navSales,
    ),
    _NavItem(
      route: AppRoutes.customers,
      moduleKey: AppModules.customers,
      icon: Icons.people_outline,
      labelBuilder: (l) => l.navCustomers,
    ),
    _NavItem(
      route: AppRoutes.customerCredits,
      moduleKey: AppModules.customerCredits,
      icon: Icons.credit_score_outlined,
      labelBuilder: (l) => l.navCustomerCredits,
    ),
    _NavItem(
      route: AppRoutes.payments,
      moduleKey: AppModules.payments,
      icon: Icons.payments_outlined,
      labelBuilder: (l) => l.navPayments,
    ),
    _NavItem(
      route: AppRoutes.reports,
      moduleKey: AppModules.reports,
      icon: Icons.assessment_outlined,
      labelBuilder: (l) => l.navReports,
    ),
    _NavItem(
      route: AppRoutes.notifications,
      moduleKey: AppModules.notifications,
      icon: Icons.notifications_outlined,
      labelBuilder: (l) => l.navNotifications,
    ),
    _NavItem(
      route: AppRoutes.userManagement,
      moduleKey: AppModules.userManagement,
      icon: Icons.manage_accounts_outlined,
      labelBuilder: (l) => l.navUserManagement,
    ),
    _NavItem(
      route: AppRoutes.settings,
      moduleKey: AppModules.settings,
      icon: Icons.settings_outlined,
      labelBuilder: (l) => l.navSettings,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final AuthState authState = context.watch<AuthCubit>().state;

    final List<_NavItem> visibleItems = authState is AuthAuthenticated
        ? _items
              .where((_NavItem item) => authState.canView(item.moduleKey))
              .toList()
        : _items;

    final _NavItem activeItem = visibleItems.firstWhere(
      (item) => currentLocation.startsWith(item.route),
      orElse: () => visibleItems.isNotEmpty ? visibleItems.first : _items.first,
    );

    return Scaffold(
      body: Row(
        children: <Widget>[
          Container(
            width: 248,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                right: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Row(
                    children: <Widget>[
                      const AppLogo(size: 40, borderRadius: 10),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              authState is AuthAuthenticated
                                  ? authState.settings.businessName
                                  : l10n.appTitle,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.appSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    itemCount: visibleItems.length,
                    itemBuilder: (BuildContext context, int index) {
                      final _NavItem item = visibleItems[index];
                      final bool selected =
                          currentLocation.startsWith(item.route);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: ListTile(
                          dense: true,
                          selected: selected,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          selectedTileColor:
                              theme.colorScheme.primaryContainer,
                          leading: Icon(
                            item.icon,
                            size: 20,
                            color: selected
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          title: Text(
                            item.labelBuilder(l10n),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: selected
                                  ? theme.colorScheme.onPrimaryContainer
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                          onTap: () => context.go(item.route),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: <Widget>[
                Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    border: Border(
                      bottom: BorderSide(
                        color: theme.colorScheme.outlineVariant
                            .withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Text(
                        activeItem.labelBuilder(l10n),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Chip(
                        avatar: Icon(
                          Icons.storage_outlined,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        label: Text(
                          l10n.offlineBadge,
                          style: theme.textTheme.labelMedium,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      if (authState is AuthAuthenticated) ...<Widget>[
                        const SizedBox(width: 12),
                        PopupMenuButton<String>(
                          tooltip: authState.user.fullName,
                          onSelected: (String value) async {
                            if (value == 'change_password') {
                              await showDialog<bool>(
                                context: context,
                                builder: (_) => ChangePasswordDialog(
                                  userId: authState.user.id,
                                ),
                              );
                            } else if (value == 'logout') {
                              await context.read<AuthCubit>().logout();
                            }
                          },
                          itemBuilder: (BuildContext context) =>
                              <PopupMenuEntry<String>>[
                            PopupMenuItem<String>(
                              enabled: false,
                              child: Text(
                                '${authState.user.fullName} (${authState.role.name})',
                              ),
                            ),
                            const PopupMenuDivider(),
                            PopupMenuItem<String>(
                              value: 'change_password',
                              child: Text(l10n.authChangePassword),
                            ),
                            PopupMenuItem<String>(
                              value: 'logout',
                              child: Text(l10n.authLogout),
                            ),
                          ],
                          child: Chip(
                            avatar: const Icon(Icons.account_circle_outlined),
                            label: Text(authState.user.username),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
