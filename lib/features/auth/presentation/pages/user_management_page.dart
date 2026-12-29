import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/right_side_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/entities/auth_entities.dart';
import '../bloc/auth_cubit.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final AuthRepository _repo = sl<AuthRepository>();

  bool _loading = true;
  List<AppUser> _users = <AppUser>[];
  List<AppRole> _roles = <AppRole>[];
  List<AuditLogEntry> _logs = <AuditLogEntry>[];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final List<AppUser> users = await _repo.listUsers();
    final List<AppRole> roles = await _repo.listRoles();
    final List<AuditLogEntry> logs = await _repo.listAuditLogs();
    if (mounted) {
      setState(() {
        _users = users;
        _roles = roles;
        _logs = logs;
        _loading = false;
      });
    }
  }

  Future<void> _showUserDialog({AppUser? existing}) async {
    final AuthState authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) return;
    final AppLocalizations l10n = AppLocalizations.of(context);

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController fullNameCtrl =
        TextEditingController(text: existing?.fullName ?? '');
    final TextEditingController usernameCtrl =
        TextEditingController(text: existing?.username ?? '');
    final TextEditingController passwordCtrl = TextEditingController();
    int roleId = existing?.roleId ?? (_roles.isNotEmpty ? _roles.first.id : 1);
    bool isActive = existing?.isActive ?? true;
    String? error;

    final bool? saved = await showRightSideSheet<bool>(
      context: context,
      width: 460,
      title: existing == null ? l10n.usersAddUser : l10n.usersEditUser,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (error != null) ...<Widget>[
                            Text(
                              error!,
                              style: TextStyle(
                                color: Theme.of(ctx).colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: fullNameCtrl,
                            decoration: InputDecoration(
                              labelText: l10n.usersFullName,
                            ),
                            validator: (String? v) =>
                                (v == null || v.trim().isEmpty)
                                    ? l10n.validationRequired
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: usernameCtrl,
                            enabled: existing == null,
                            decoration: InputDecoration(
                              labelText: l10n.authUsername,
                            ),
                            validator: (String? v) =>
                                (v == null || v.trim().length < 3)
                                    ? l10n.validationMinLength(3)
                                    : null,
                          ),
                          if (existing == null) ...<Widget>[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: passwordCtrl,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: l10n.authPassword,
                              ),
                              validator: (String? v) =>
                                  (v == null || v.length < 6)
                                      ? l10n.validationMinLength(6)
                                      : null,
                            ),
                          ],
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            initialValue: roleId,
                            decoration: InputDecoration(labelText: l10n.usersRole),
                            items: _roles
                                .map(
                                  (AppRole r) => DropdownMenuItem<int>(
                                    value: r.id,
                                    child: Text(r.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (int? v) {
                              if (v != null) setSheetState(() => roleId = v);
                            },
                          ),
                          if (existing != null &&
                              existing.id != authState.user.id) ...<Widget>[
                            const SizedBox(height: 12),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.usersActive),
                              value: isActive,
                              onChanged: (bool v) =>
                                  setSheetState(() => isActive = v),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: Text(l10n.commonCancel),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          try {
                            if (existing == null) {
                              await _repo.createUser(
                                fullName: fullNameCtrl.text,
                                username: usernameCtrl.text,
                                password: passwordCtrl.text,
                                roleId: roleId,
                                actorUserId: authState.user.id,
                              );
                            } else {
                              await _repo.updateUser(
                                userId: existing.id,
                                fullName: fullNameCtrl.text,
                                roleId: roleId,
                                isActive: isActive,
                                actorUserId: authState.user.id,
                              );
                            }
                            if (ctx.mounted) Navigator.of(ctx).pop(true);
                          } catch (e) {
                            setSheetState(() => error = e.toString());
                          }
                        },
                        child: Text(l10n.commonSave),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true) {
      await _loadData();
      if (mounted) await context.read<AuthCubit>().refreshSettings();
    }
  }

  Future<void> _showResetPasswordDialog(AppUser user) async {
    final AuthState authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController passwordCtrl = TextEditingController();

    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: Text('${l10n.usersResetPassword}: ${user.username}'),
          content: SizedBox(
            width: 380,
            child: Form(
              key: formKey,
              child: TextFormField(
                controller: passwordCtrl,
                obscureText: true,
                decoration: InputDecoration(labelText: l10n.authNewPassword),
                validator: (String? v) => (v == null || v.length < 6)
                    ? l10n.validationMinLength(6)
                    : null,
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                await _repo.resetUserPassword(
                  userId: user.id,
                  newPassword: passwordCtrl.text,
                  actorUserId: authState.user.id,
                );
                if (ctx.mounted) Navigator.of(ctx).pop(true);
              },
              child: Text(l10n.commonSave),
            ),
          ],
        );
      },
    );

    if (saved == true) {
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState authState = context.watch<AuthCubit>().state;
    final bool canManage =
        authState is AuthAuthenticated &&
        authState.canEdit(AppModules.userManagement);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: <Tab>[
                  Tab(
                    icon: const Icon(Icons.people_outline),
                    text: l10n.usersTabStaff,
                  ),
                  Tab(
                    icon: const Icon(Icons.admin_panel_settings_outlined),
                    text: l10n.usersTabRoles,
                  ),
                  Tab(
                    icon: const Icon(Icons.history_outlined),
                    text: l10n.usersTabAuditLogs,
                  ),
                ],
              ),
            ),
            if (canManage)
              FilledButton.icon(
                onPressed: () => _showUserDialog(),
                icon: const Icon(Icons.person_add_outlined),
                label: Text(l10n.usersAddUser),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  controller: _tabController,
                  children: <Widget>[
                    _buildUsersTab(l10n, canManage),
                    _buildRolesTab(l10n, canManage, authState),
                    _buildAuditTab(l10n),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildUsersTab(AppLocalizations l10n, bool canManage) {
    return Card(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
          columns: <DataColumn>[
            DataColumn(label: Text(l10n.usersFullName)),
            DataColumn(label: Text(l10n.authUsername)),
            DataColumn(label: Text(l10n.usersRole)),
            DataColumn(label: Text(l10n.usersStatus)),
            if (canManage) DataColumn(label: Text(l10n.commonActions)),
          ],
          rows: _users.map((AppUser u) {
            return DataRow(
              cells: <DataCell>[
                DataCell(Text(u.fullName)),
                DataCell(Text(u.username)),
                DataCell(Text(u.roleName)),
                DataCell(
                  Chip(
                    label: Text(
                      u.isActive ? l10n.usersActive : l10n.usersInactive,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                if (canManage)
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        IconButton(
                          tooltip: l10n.usersEditUser,
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _showUserDialog(existing: u),
                        ),
                        IconButton(
                          tooltip: l10n.usersResetPassword,
                          icon: const Icon(Icons.lock_reset_outlined, size: 20),
                          onPressed: () => _showResetPasswordDialog(u),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          }).toList(),
        ),
        ),
      ),
    );
  }

  Widget _buildRolesTab(
    AppLocalizations l10n,
    bool canManage,
    AuthState authState,
  ) {
    return ListView.separated(
      itemCount: _roles.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) {
        final AppRole role = _roles[index];
        return Card(
          child: ExpansionTile(
            title: Text(role.name),
            subtitle: role.description != null ? Text(role.description!) : null,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: AppModules.all.map((String moduleKey) {
                    final ModulePermission perm =
                        role.permissions[moduleKey] ??
                        ModulePermission(
                          moduleKey: moduleKey,
                          canView: false,
                          canCreate: false,
                          canEdit: false,
                          canDelete: false,
                        );
                    return Row(
                      children: <Widget>[
                        Expanded(
                          flex: 2,
                          child: Text(moduleKey),
                        ),
                        _permCheckbox(
                          label: 'View',
                          value: perm.canView,
                          enabled: canManage && role.name != 'Administrator',
                          onChanged: (bool val) => _updateSinglePerm(
                            role,
                            perm.copyWith(canView: val),
                            authState,
                          ),
                        ),
                        _permCheckbox(
                          label: 'Create',
                          value: perm.canCreate,
                          enabled: canManage && role.name != 'Administrator',
                          onChanged: (bool val) => _updateSinglePerm(
                            role,
                            perm.copyWith(canCreate: val),
                            authState,
                          ),
                        ),
                        _permCheckbox(
                          label: 'Edit',
                          value: perm.canEdit,
                          enabled: canManage && role.name != 'Administrator',
                          onChanged: (bool val) => _updateSinglePerm(
                            role,
                            perm.copyWith(canEdit: val),
                            authState,
                          ),
                        ),
                        _permCheckbox(
                          label: 'Delete',
                          value: perm.canDelete,
                          enabled: canManage && role.name != 'Administrator',
                          onChanged: (bool val) => _updateSinglePerm(
                            role,
                            perm.copyWith(canDelete: val),
                            authState,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _permCheckbox({
    required String label,
    required bool value,
    required bool enabled,
    required ValueChanged<bool> onChanged,
  }) {
    return Expanded(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Checkbox(
            value: value,
            onChanged: enabled ? (bool? v) => onChanged(v ?? false) : null,
          ),
          Text(label),
        ],
      ),
    );
  }

  Future<void> _updateSinglePerm(
    AppRole role,
    ModulePermission updated,
    AuthState authState,
  ) async {
    if (authState is! AuthAuthenticated) return;
    final List<ModulePermission> allPerms = AppModules.all.map((String k) {
      if (k == updated.moduleKey) return updated;
      return role.permissions[k] ??
          ModulePermission(
            moduleKey: k,
            canView: false,
            canCreate: false,
            canEdit: false,
            canDelete: false,
          );
    }).toList();
    await _repo.updateRolePermissions(
      roleId: role.id,
      permissions: allPerms,
      actorUserId: authState.user.id,
    );
    await _loadData();
    if (mounted) await context.read<AuthCubit>().refreshSettings();
  }

  Widget _buildAuditTab(AppLocalizations l10n) {
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
    return Card(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
          columns: <DataColumn>[
            DataColumn(label: Text(l10n.auditTime)),
            DataColumn(label: Text(l10n.authUsername)),
            DataColumn(label: Text(l10n.auditAction)),
            DataColumn(label: Text(l10n.auditDetails)),
          ],
          rows: _logs.map((AuditLogEntry entry) {
            return DataRow(
              cells: <DataCell>[
                DataCell(Text(fmt.format(entry.createdAt))),
                DataCell(Text(entry.username ?? 'system')),
                DataCell(Text(entry.action)),
                DataCell(Text(entry.details ?? '')),
              ],
            );
          }).toList(),
        ),
        ),
      ),
    );
  }
}
