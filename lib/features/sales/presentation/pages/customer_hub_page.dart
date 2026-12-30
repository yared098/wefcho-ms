import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import 'customer_credits_page.dart';
import 'customers_page.dart';

/// One place for customer profiles, balances, and credit follow-up.
class CustomerHubPage extends StatelessWidget {
  const CustomerHubPage({super.key, this.initialCreditsTab = false});

  final bool initialCreditsTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthCubit>().state;
    final canCustomers =
        auth is AuthAuthenticated && auth.canView(AppModules.customers);
    final canCredits =
        auth is AuthAuthenticated && auth.canView(AppModules.customerCredits);

    if (!canCustomers && !canCredits) {
      return Center(child: Text(l10n.customerHubAccessDenied));
    }

    final tabs = <Widget>[
      if (canCustomers) const CustomersPage(),
      if (canCredits) const CustomerCreditsPage(),
    ];
    if (tabs.length == 1) {
      return Column(
        children: [
          _CustomerHeader(l10n: l10n),
          Expanded(child: tabs.single),
        ],
      );
    }

    final initialIndex = initialCreditsTab ? 1 : 0;
    return DefaultTabController(
      length: 2,
      initialIndex: initialIndex,
      child: Column(
        children: [
          _CustomerHeader(l10n: l10n),
          Padding(
            padding: EdgeInsets.fromLTRB(
              MediaQuery.sizeOf(context).width < 600 ? 8 : 20,
              8,
              MediaQuery.sizeOf(context).width < 600 ? 8 : 20,
              8,
            ),
            child: Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: TabBar(
                isScrollable: true,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: [
                  Tab(
                    icon: const Icon(Icons.people_outline),
                    text: l10n.navCustomers,
                  ),
                  Tab(
                    icon: const Icon(Icons.credit_score_outlined),
                    text: l10n.navCustomerCredits,
                  ),
                ],
              ),
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [CustomersPage(), CustomerCreditsPage()],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerHeader extends StatelessWidget {
  const _CustomerHeader({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool compact = MediaQuery.sizeOf(context).width < 600;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 8 : 20,
        compact ? 8 : 20,
        compact ? 8 : 20,
        4,
      ),
      child: Card(
        margin: EdgeInsets.zero,
        color: theme.colorScheme.surfaceContainerLow,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 22,
            vertical: compact ? 12 : 18,
          ),
          child: Row(
            children: [
              Container(
                width: compact ? 40 : 52,
                height: compact ? 40 : 52,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.groups_outlined,
                  size: compact ? 22 : 28,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              SizedBox(width: compact ? 10 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.navCustomers,
                      style:
                          (compact
                                  ? theme.textTheme.titleMedium
                                  : theme.textTheme.headlineSmall)
                              ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.customerHubSubtitle,
                      style:
                          (compact
                                  ? theme.textTheme.bodySmall
                                  : theme.textTheme.bodyMedium)
                              ?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
