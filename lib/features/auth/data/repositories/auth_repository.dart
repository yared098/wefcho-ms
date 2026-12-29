import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/security/password_hasher.dart';
import '../../domain/entities/auth_entities.dart';

class AuthException implements Exception {
  AuthException(this.code, this.message);
  final String code;
  final String message;

  @override
  String toString() => message;
}

class AuthSession {
  const AuthSession({
    required this.user,
    required this.role,
    required this.settings,
  });

  final AppUser user;
  final AppRole role;
  final BusinessSettings settings;
}

/// SQLite-backed repository for setup, authentication, roles, users, and audit logs.
class AuthRepository {
  AuthRepository(this._database);

  final AppDatabase _database;

  Database get _db => _database.raw;

  Future<BusinessSettings> getBusinessSettings() async {
    final List<Map<String, Object?>> rows = await _db.query(
      'business_settings',
      where: 'id = 1',
      limit: 1,
    );
    if (rows.isEmpty) {
      throw StateError('business_settings row (id=1) is missing');
    }
    return BusinessSettings.fromMap(rows.first);
  }

  Future<void> updateBusinessSettings({
    String? businessName,
    String? phoneNumber,
    String? address,
    String? currencyCode,
    bool? allowNegativeStock,
    int? reminderDaysBefore,
    bool? autoBackupEnabled,
    int? autoBackupIntervalHours,
    DateTime? lastBackupAt,
    int? actorUserId,
  }) async {
    final Map<String, Object?> updates = <String, Object?>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (businessName != null) updates['business_name'] = businessName.trim();
    if (phoneNumber != null) updates['phone_number'] = phoneNumber.trim();
    if (address != null) updates['address'] = address.trim();
    if (currencyCode != null) updates['currency_code'] = currencyCode.trim();
    if (allowNegativeStock != null) {
      updates['allow_negative_stock'] = allowNegativeStock ? 1 : 0;
    }
    if (reminderDaysBefore != null) {
      updates['reminder_days_before'] = reminderDaysBefore;
    }
    if (autoBackupEnabled != null) {
      updates['auto_backup_enabled'] = autoBackupEnabled ? 1 : 0;
    }
    if (autoBackupIntervalHours != null) {
      updates['auto_backup_interval_hours'] = autoBackupIntervalHours;
    }
    if (lastBackupAt != null) {
      updates['last_backup_at'] = lastBackupAt.toIso8601String();
    }

    await _db.transaction((Transaction txn) async {
      await txn.update('business_settings', updates, where: 'id = 1');
      if (actorUserId != null) {
        await _insertAuditLog(
          txn,
          userId: actorUserId,
          action: 'UPDATE_SETTINGS',
          entityType: 'business_settings',
          entityId: 1,
          details: 'Updated business settings',
        );
      }
    });
  }

  /// Completes first-time setup atomically:
  /// 1. Saves business configuration.
  /// 2. Seeds default roles and permissions.
  /// 3. Creates the initial Administrator user.
  Future<AuthSession> completeInitialSetup({
    required String businessName,
    required String adminFullName,
    required String username,
    required String password,
    required String phoneNumber,
    String? address,
    required String currencyCode,
  }) async {
    final String now = DateTime.now().toIso8601String();
    final String salt = PasswordHasher.generateSalt();
    final String hash = PasswordHasher.hashPassword(password, salt);

    late int adminUserId;

    await _db.transaction((Transaction txn) async {
      final List<Map<String, Object?>> existing = await txn.query(
        'business_settings',
        columns: <String>['setup_completed'],
        where: 'id = 1',
      );
      if (existing.isNotEmpty &&
          (existing.first['setup_completed'] as int? ?? 0) == 1) {
        throw AuthException('already_setup', 'Initial setup already completed');
      }

      await txn.update(
        'business_settings',
        <String, Object?>{
          'business_name': businessName.trim(),
          'phone_number': phoneNumber.trim(),
          'address': address?.trim().isEmpty == true ? null : address?.trim(),
          'currency_code': currencyCode.trim(),
          'setup_completed': 1,
          'updated_at': now,
        },
        where: 'id = 1',
      );

      final int adminRoleId = await _seedDefaultRoles(txn, now);

      adminUserId = await txn.insert('users', <String, Object?>{
        'full_name': adminFullName.trim(),
        'username': username.trim().toLowerCase(),
        'password_hash': hash,
        'password_salt': salt,
        'role_id': adminRoleId,
        'is_active': 1,
        'created_at': now,
        'updated_at': now,
      });

      await _insertAuditLog(
        txn,
        userId: adminUserId,
        action: 'INITIAL_SETUP',
        entityType: 'business_settings',
        entityId: 1,
        details: 'Completed initial setup for ${businessName.trim()}',
      );
    });

    final AppUser user = (await _getUserById(adminUserId))!;
    final AppRole role = (await getRoleById(user.roleId))!;
    final BusinessSettings settings = await getBusinessSettings();
    return AuthSession(user: user, role: role, settings: settings);
  }

  Future<AuthSession> login({
    required String username,
    required String password,
    bool rememberMe = true,
  }) async {
    final String normalized = username.trim().toLowerCase();
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      '''
      SELECT u.*, r.name AS role_name
      FROM users u
      INNER JOIN roles r ON r.id = u.role_id
      WHERE LOWER(u.username) = ?
      LIMIT 1
      ''',
      <Object?>[normalized],
    );

    if (rows.isEmpty) {
      throw AuthException('invalid_credentials', 'Invalid username or password');
    }

    final Map<String, Object?> row = rows.first;
    final bool isActive = (row['is_active'] as int? ?? 1) == 1;
    if (!isActive) {
      throw AuthException('account_disabled', 'User account is disabled');
    }

    final String salt = row['password_salt'] as String;
    final String expectedHash = row['password_hash'] as String;
    final bool valid = PasswordHasher.verifyPassword(
      password: password,
      salt: salt,
      expectedHash: expectedHash,
    );
    if (!valid) {
      throw AuthException('invalid_credentials', 'Invalid username or password');
    }

    final AppUser user = AppUser.fromMap(row);
    final AppRole role = (await getRoleById(user.roleId))!;

    await _db.transaction((Transaction txn) async {
      await txn.update(
        'business_settings',
        <String, Object?>{
          'remembered_user_id': rememberMe ? user.id : null,
          'last_username': user.username,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = 1',
      );
      await _insertAuditLog(
        txn,
        userId: user.id,
        action: 'LOGIN',
        entityType: 'user',
        entityId: user.id,
        details: 'User ${user.username} signed in',
      );
    });

    final BusinessSettings settings = await getBusinessSettings();
    return AuthSession(user: user, role: role, settings: settings);
  }

  /// Restores a remembered local session if `remembered_user_id` is set and active.
  Future<AuthSession?> restoreRememberedSession() async {
    final BusinessSettings settings = await getBusinessSettings();
    final int? userId = settings.rememberedUserId;
    if (!settings.setupCompleted || userId == null) return null;

    final AppUser? user = await _getUserById(userId);
    if (user == null || !user.isActive) {
      await clearRememberedSession();
      return null;
    }
    final AppRole? role = await getRoleById(user.roleId);
    if (role == null) return null;
    return AuthSession(user: user, role: role, settings: settings);
  }

  Future<void> clearRememberedSession() async {
    await _db.update(
      'business_settings',
      <String, Object?>{
        'remembered_user_id': null,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = 1',
    );
  }

  Future<void> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final List<Map<String, Object?>> rows = await _db.query(
      'users',
      where: 'id = ?',
      whereArgs: <Object?>[userId],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw AuthException('user_not_found', 'User not found');
    }

    final Map<String, Object?> row = rows.first;
    final bool valid = PasswordHasher.verifyPassword(
      password: currentPassword,
      salt: row['password_salt'] as String,
      expectedHash: row['password_hash'] as String,
    );
    if (!valid) {
      throw AuthException('invalid_credentials', 'Current password is incorrect');
    }

    final String newSalt = PasswordHasher.generateSalt();
    final String newHash = PasswordHasher.hashPassword(newPassword, newSalt);
    final String now = DateTime.now().toIso8601String();

    await _db.transaction((Transaction txn) async {
      await txn.update(
        'users',
        <String, Object?>{
          'password_hash': newHash,
          'password_salt': newSalt,
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: <Object?>[userId],
      );
      await _insertAuditLog(
        txn,
        userId: userId,
        action: 'CHANGE_PASSWORD',
        entityType: 'user',
        entityId: userId,
        details: 'Changed own password',
      );
    });
  }

  Future<List<AppUser>> listUsers() async {
    final List<Map<String, Object?>> rows = await _db.rawQuery('''
      SELECT u.*, r.name AS role_name
      FROM users u
      INNER JOIN roles r ON r.id = u.role_id
      ORDER BY u.id ASC
    ''');
    return rows.map(AppUser.fromMap).toList();
  }

  Future<AppUser> createUser({
    required String fullName,
    required String username,
    required String password,
    required int roleId,
    required int actorUserId,
  }) async {
    final String normalized = username.trim().toLowerCase();
    final List<Map<String, Object?>> existing = await _db.query(
      'users',
      columns: <String>['id'],
      where: 'LOWER(username) = ?',
      whereArgs: <Object?>[normalized],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw AuthException('username_taken', 'Username already exists');
    }

    final String now = DateTime.now().toIso8601String();
    final String salt = PasswordHasher.generateSalt();
    final String hash = PasswordHasher.hashPassword(password, salt);

    late int id;
    await _db.transaction((Transaction txn) async {
      id = await txn.insert('users', <String, Object?>{
        'full_name': fullName.trim(),
        'username': normalized,
        'password_hash': hash,
        'password_salt': salt,
        'role_id': roleId,
        'is_active': 1,
        'created_at': now,
        'updated_at': now,
      });
      await _insertAuditLog(
        txn,
        userId: actorUserId,
        action: 'CREATE_USER',
        entityType: 'user',
        entityId: id,
        details: 'Created user $normalized',
      );
    });

    return (await _getUserById(id))!;
  }

  Future<void> updateUser({
    required int userId,
    required String fullName,
    required int roleId,
    required bool isActive,
    required int actorUserId,
  }) async {
    final String now = DateTime.now().toIso8601String();
    await _db.transaction((Transaction txn) async {
      await txn.update(
        'users',
        <String, Object?>{
          'full_name': fullName.trim(),
          'role_id': roleId,
          'is_active': isActive ? 1 : 0,
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: <Object?>[userId],
      );
      await _insertAuditLog(
        txn,
        userId: actorUserId,
        action: 'UPDATE_USER',
        entityType: 'user',
        entityId: userId,
        details: 'Updated user #$userId (active=$isActive, roleId=$roleId)',
      );
    });
  }

  Future<void> resetUserPassword({
    required int userId,
    required String newPassword,
    required int actorUserId,
  }) async {
    final String salt = PasswordHasher.generateSalt();
    final String hash = PasswordHasher.hashPassword(newPassword, salt);
    final String now = DateTime.now().toIso8601String();

    await _db.transaction((Transaction txn) async {
      await txn.update(
        'users',
        <String, Object?>{
          'password_hash': hash,
          'password_salt': salt,
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: <Object?>[userId],
      );
      await _insertAuditLog(
        txn,
        userId: actorUserId,
        action: 'RESET_PASSWORD',
        entityType: 'user',
        entityId: userId,
        details: 'Reset password for user #$userId',
      );
    });
  }

  Future<List<AppRole>> listRoles() async {
    final List<Map<String, Object?>> roleRows = await _db.query(
      'roles',
      orderBy: 'id ASC',
    );
    final List<AppRole> result = <AppRole>[];
    for (final Map<String, Object?> row in roleRows) {
      final int roleId = row['id'] as int;
      final Map<String, ModulePermission> perms =
          await _getPermissionsForRole(roleId);
      result.add(
        AppRole(
          id: roleId,
          name: row['name'] as String,
          description: row['description'] as String?,
          isSystem: (row['is_system'] as int? ?? 0) == 1,
          permissions: perms,
        ),
      );
    }
    return result;
  }

  Future<AppRole?> getRoleById(int roleId) async {
    final List<Map<String, Object?>> rows = await _db.query(
      'roles',
      where: 'id = ?',
      whereArgs: <Object?>[roleId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final Map<String, Object?> row = rows.first;
    final Map<String, ModulePermission> perms =
        await _getPermissionsForRole(roleId);
    return AppRole(
      id: roleId,
      name: row['name'] as String,
      description: row['description'] as String?,
      isSystem: (row['is_system'] as int? ?? 0) == 1,
      permissions: perms,
    );
  }

  Future<void> updateRolePermissions({
    required int roleId,
    required List<ModulePermission> permissions,
    required int actorUserId,
  }) async {
    await _db.transaction((Transaction txn) async {
      for (final ModulePermission perm in permissions) {
        await txn.insert(
          'permissions',
          <String, Object?>{
            'role_id': roleId,
            'module_key': perm.moduleKey,
            'can_view': perm.canView ? 1 : 0,
            'can_create': perm.canCreate ? 1 : 0,
            'can_edit': perm.canEdit ? 1 : 0,
            'can_delete': perm.canDelete ? 1 : 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await _insertAuditLog(
        txn,
        userId: actorUserId,
        action: 'UPDATE_PERMISSIONS',
        entityType: 'role',
        entityId: roleId,
        details: 'Updated permissions for role #$roleId',
      );
    });
  }

  Future<List<AuditLogEntry>> listAuditLogs({int limit = 150}) async {
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      '''
      SELECT a.*, u.username AS username
      FROM audit_logs a
      LEFT JOIN users u ON u.id = a.user_id
      ORDER BY a.id DESC
      LIMIT ?
      ''',
      <Object?>[limit],
    );
    return rows.map(AuditLogEntry.fromMap).toList();
  }

  Future<void> logAudit({
    required int? userId,
    required String action,
    required String entityType,
    int? entityId,
    String? details,
  }) async {
    await _insertAuditLog(
      _db,
      userId: userId,
      action: action,
      entityType: entityType,
      entityId: entityId,
      details: details,
    );
  }

  Future<AppUser?> _getUserById(int id) async {
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      '''
      SELECT u.*, r.name AS role_name
      FROM users u
      INNER JOIN roles r ON r.id = u.role_id
      WHERE u.id = ?
      LIMIT 1
      ''',
      <Object?>[id],
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  Future<Map<String, ModulePermission>> _getPermissionsForRole(int roleId) async {
    final List<Map<String, Object?>> rows = await _db.query(
      'permissions',
      where: 'role_id = ?',
      whereArgs: <Object?>[roleId],
    );
    final Map<String, ModulePermission> map = <String, ModulePermission>{};
    for (final Map<String, Object?> row in rows) {
      final ModulePermission perm = ModulePermission.fromMap(row);
      map[perm.moduleKey] = perm;
    }
    return map;
  }

  Future<int> _seedDefaultRoles(Transaction txn, String now) async {
    final int adminRoleId = await txn.insert('roles', <String, Object?>{
      'name': 'Administrator',
      'description': 'Full access to all modules and system settings',
      'is_system': 1,
      'created_at': now,
    });
    for (final String module in AppModules.all) {
      await txn.insert('permissions', <String, Object?>{
        'role_id': adminRoleId,
        'module_key': module,
        'can_view': 1,
        'can_create': 1,
        'can_edit': 1,
        'can_delete': 1,
      });
    }

    final int warehouseRoleId = await txn.insert('roles', <String, Object?>{
      'name': 'Warehouse Manager',
      'description': 'Manages products, categories, stock, and warehouse alerts',
      'is_system': 1,
      'created_at': now,
    });
    const Set<String> warehouseModules = <String>{
      AppModules.dashboard,
      AppModules.products,
      AppModules.categories,
      AppModules.warehouse,
      AppModules.stockMovements,
      AppModules.reports,
      AppModules.notifications,
    };
    for (final String module in AppModules.all) {
      final bool allowed = warehouseModules.contains(module);
      await txn.insert('permissions', <String, Object?>{
        'role_id': warehouseRoleId,
        'module_key': module,
        'can_view': allowed ? 1 : 0,
        'can_create': allowed && module != AppModules.reports ? 1 : 0,
        'can_edit': allowed && module != AppModules.reports ? 1 : 0,
        'can_delete': 0,
      });
    }

    final int salespersonRoleId = await txn.insert('roles', <String, Object?>{
      'name': 'Salesperson',
      'description': 'Handles sales, customers, credits, and payments',
      'is_system': 1,
      'created_at': now,
    });
    const Set<String> salesModules = <String>{
      AppModules.dashboard,
      AppModules.products,
      AppModules.sales,
      AppModules.customers,
      AppModules.customerCredits,
      AppModules.payments,
      AppModules.notifications,
    };
    for (final String module in AppModules.all) {
      final bool allowed = salesModules.contains(module);
      await txn.insert('permissions', <String, Object?>{
        'role_id': salespersonRoleId,
        'module_key': module,
        'can_view': allowed ? 1 : 0,
        'can_create':
            allowed && module != AppModules.products && module != AppModules.dashboard
                ? 1
                : 0,
        'can_edit': allowed && module == AppModules.customers ? 1 : 0,
        'can_delete': 0,
      });
    }

    final int accountantRoleId = await txn.insert('roles', <String, Object?>{
      'name': 'Accountant',
      'description': 'Oversees credits, payments, reports, and audit records',
      'is_system': 1,
      'created_at': now,
    });
    const Set<String> accountantModules = <String>{
      AppModules.dashboard,
      AppModules.sales,
      AppModules.customers,
      AppModules.customerCredits,
      AppModules.payments,
      AppModules.reports,
      AppModules.notifications,
    };
    for (final String module in AppModules.all) {
      final bool allowed = accountantModules.contains(module);
      await txn.insert('permissions', <String, Object?>{
        'role_id': accountantRoleId,
        'module_key': module,
        'can_view': allowed ? 1 : 0,
        'can_create': allowed && module == AppModules.payments ? 1 : 0,
        'can_edit': 0,
        'can_delete': 0,
      });
    }

    return adminRoleId;
  }

  Future<void> _insertAuditLog(
    DatabaseExecutor db, {
    required int? userId,
    required String action,
    required String entityType,
    int? entityId,
    String? details,
  }) async {
    await db.insert('audit_logs', <String, Object?>{
      'user_id': userId,
      'action': action,
      'entity_type': entityType,
      'entity_id': entityId,
      'details': details,
      'created_at': DateTime.now().toIso8601String(),
    });
  }
}
