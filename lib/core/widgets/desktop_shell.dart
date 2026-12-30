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
    this.alsoRequiresModule,
  });

  final String route;
  final String moduleKey;
  final String? alsoRequiresModule;
  final IconData icon;
  final String Function(AppLocalizations l10n) labelBuilder;
}

/// Responsive shell: persistent sidebar on wide desktop, drawer on mobile/tablet.
class DesktopShell extends StatelessWidget {
  const DesktopShell({
    required this.child,
    required this.currentLocation,
    super.key,
  });

  final Widget child;
  final String currentLocation;

  static const double _desktopBreakpoint = 900;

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
      alsoRequiresModule: AppModules.customerCredits,
      icon: Icons.people_outline,
      labelBuilder: (l) => l.navCustomers,
    ),
    _NavItem(
      route: AppRoutes.payments,
      moduleKey: AppModules.payments,
      icon: Icons.payments_outlined,
      labelBuilder: (l) => l.navPayments,
    ),
    _NavItem(
      route: AppRoutes.userManagement,
      moduleKey: AppModules.userManagement,
      icon: Icons.manage_accounts_outlined,
      labelBuilder: (l) => l.navUserManagement,
    ),
    _NavItem(
      route: AppRoutes.workers,
      moduleKey: AppModules.workers,
      icon: Icons.badge_outlined,
      labelBuilder: (l) => l.navWorkers,
    ),
    _NavItem(
      route: AppRoutes.settings,
      moduleKey: AppModules.settings,
      icon: Icons.settings_outlined,
      labelBuilder: (l) => l.navSettings,
    ),
  ];

  Widget _buildSidebarContent(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    AuthState authState,
    List<_NavItem> visibleItems, {
    bool closeDrawerOnTap = false,
  }) {
    return Column(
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
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            itemCount: visibleItems.length,
            itemBuilder: (BuildContext context, int index) {
              final _NavItem item = visibleItems[index];
              final bool selected =
                  currentLocation.startsWith(item.route) ||
                  (item.route == AppRoutes.customers &&
                      currentLocation.startsWith(AppRoutes.customerCredits));
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: ListTile(
                  dense: true,
                  selected: selected,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  selectedTileColor: theme.colorScheme.primaryContainer,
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
                  onTap: () {
                    if (closeDrawerOnTap) {
                      Navigator.of(context).pop();
                    }
                    context.go(item.route);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUserMenu(
    BuildContext context,
    AppLocalizations l10n,
    AuthAuthenticated authState,
    bool compact,
  ) {
    return PopupMenuButton<String>(
      tooltip: authState.user.fullName,
      onSelected: (String value) async {
        if (value == 'change_password') {
          await showDialog<bool>(
            context: context,
            builder: (_) => ChangePasswordDialog(userId: authState.user.id),
          );
        } else if (value == 'logout') {
          await context.read<AuthCubit>().logout();
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          enabled: false,
          child: Text('${authState.user.fullName} (${authState.role.name})'),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'change_password',
          child: Text(l10n.authChangePassword),
        ),
        PopupMenuItem<String>(value: 'logout', child: Text(l10n.authLogout)),
      ],
      child: compact
          ? const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.account_circle_outlined),
            )
          : Chip(
              avatar: const Icon(Icons.account_circle_outlined),
              label: Text(authState.user.username),
              visualDensity: VisualDensity.compact,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final AuthState authState = context.watch<AuthCubit>().state;
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isDesktop = screenWidth >= _desktopBreakpoint;

    final List<_NavItem> visibleItems = authState is AuthAuthenticated
        ? _items
              .where(
                (_NavItem item) =>
                    authState.canView(item.moduleKey) ||
                    (item.alsoRequiresModule != null &&
                        authState.canView(item.alsoRequiresModule!)),
              )
              .toList()
        : _items;

    final _NavItem activeItem = visibleItems.firstWhere(
      (item) =>
          currentLocation.startsWith(item.route) ||
          (item.route == AppRoutes.products &&
              currentLocation.startsWith(AppRoutes.categories)),
      orElse: () => visibleItems.isNotEmpty ? visibleItems.first : _items.first,
    );

    if (!isDesktop) {
      final int mobileIndex = currentLocation.startsWith(AppRoutes.dashboard)
          ? 0
          : currentLocation.startsWith(AppRoutes.products) ||
                currentLocation.startsWith(AppRoutes.categories)
          ? 1
          : currentLocation.startsWith(AppRoutes.sales) ||
                currentLocation.startsWith(AppRoutes.payments)
          ? 2
          : currentLocation.startsWith(AppRoutes.customers) ||
                currentLocation.startsWith(AppRoutes.customerCredits)
          ? 3
          : 4;
      final ThemeData compactTheme = theme.copyWith(
        visualDensity: VisualDensity.compact,
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
        ),
      );
      return Theme(
        data: compactTheme,
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 52,
            title: Text(
              activeItem.labelBuilder(l10n),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            actions: <Widget>[
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.offlineBadge,
                icon: Icon(
                  Icons.storage_outlined,
                  color: theme.colorScheme.primary,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l10n.offlineBadge)));
                },
              ),
              if (authState is AuthAuthenticated)
                _buildUserMenu(context, l10n, authState, true),
            ],
          ),
          drawer: Drawer(
            width: screenWidth < 360 ? screenWidth * 0.88 : 304,
            child: SafeArea(
              child: _buildSidebarContent(
                context,
                l10n,
                theme,
                authState,
                visibleItems,
                closeDrawerOnTap: true,
              ),
            ),
          ),
          body: Padding(padding: const EdgeInsets.all(8), child: child),
          bottomNavigationBar: NavigationBarTheme(
            data: NavigationBarThemeData(
              height: 62,
              labelTextStyle: WidgetStatePropertyAll<TextStyle?>(
                theme.textTheme.labelSmall?.copyWith(fontSize: 10.5),
              ),
            ),
            child: Builder(
              builder: (BuildContext scaffoldContext) => NavigationBar(
                selectedIndex: mobileIndex,
                onDestinationSelected: (int index) {
                  switch (index) {
                    case 0:
                      context.go(AppRoutes.dashboard);
                      break;
                    case 1:
                      context.go(AppRoutes.products);
                      break;
                    case 2:
                      context.go(AppRoutes.sales);
                      break;
                    case 3:
                      context.go(AppRoutes.customers);
                      break;
                    default:
                      Scaffold.of(scaffoldContext).openDrawer();
                      break;
                  }
                },
                destinations: <NavigationDestination>[
                  NavigationDestination(
                    icon: const Icon(Icons.dashboard_outlined),
                    selectedIcon: const Icon(Icons.dashboard_rounded),
                    label: l10n.navDashboard,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.inventory_2_outlined),
                    selectedIcon: const Icon(Icons.inventory_2_rounded),
                    label: l10n.navProducts,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.point_of_sale_outlined),
                    selectedIcon: const Icon(Icons.point_of_sale_rounded),
                    label: l10n.navSales,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.people_outline),
                    selectedIcon: const Icon(Icons.people_rounded),
                    label: l10n.navCustomers,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.menu_rounded),
                    label: l10n.commonActions,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: <Widget>[
          Container(
            width: 248,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                right: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              ),
            ),
            child: _buildSidebarContent(
              context,
              l10n,
              theme,
              authState,
              visibleItems,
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
                        color: theme.colorScheme.outlineVariant.withValues(
                          alpha: 0.5,
                        ),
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
                        _buildUserMenu(context, l10n, authState, false),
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
