import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../auth/presentation/pages/user_management_page.dart';
import 'workers_page.dart';

/// Groups staff records and application accounts behind one navigation entry.
class PeoplePage extends StatelessWidget {
  const PeoplePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthCubit>().state;
    final canUsers =
        auth is AuthAuthenticated && auth.canView(AppModules.userManagement);
    final canWorkers =
        auth is AuthAuthenticated && auth.canView(AppModules.workers);

    if (canUsers && canWorkers) {
      return DefaultTabController(
        length: 2,
        child: Column(
          children: [
            _PeopleHeader(title: l10n.navPeople, subtitle: l10n.peopleSubtitle),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: TabBar(
                  isScrollable: true,
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  tabs: [
                    Tab(
                      icon: const Icon(Icons.manage_accounts_outlined),
                      text: l10n.peopleUsersTab,
                    ),
                    Tab(
                      icon: const Icon(Icons.badge_outlined),
                      text: l10n.peopleWorkersTab,
                    ),
                  ],
                ),
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [UserManagementPage(), WorkersPage()],
              ),
            ),
          ],
        ),
      );
    }
    if (canUsers || canWorkers) {
      return Column(
        children: [
          _PeopleHeader(title: l10n.navPeople, subtitle: l10n.peopleSubtitle),
          Expanded(
            child: canUsers ? const UserManagementPage() : const WorkersPage(),
          ),
        ],
      );
    }
    return Center(child: Text(l10n.peopleAccessDenied));
  }
}

class _PeopleHeader extends StatelessWidget {
  const _PeopleHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Card(
        margin: EdgeInsets.zero,
        color: theme.colorScheme.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.groups_2_outlined,
                  color: theme.colorScheme.onPrimaryContainer,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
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
