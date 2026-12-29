import 'package:equatable/equatable.dart';

class ModulePermission extends Equatable {
  const ModulePermission({
    required this.moduleKey,
    required this.canView,
    required this.canCreate,
    required this.canEdit,
    required this.canDelete,
  });

  final String moduleKey;
  final bool canView;
  final bool canCreate;
  final bool canEdit;
  final bool canDelete;

  factory ModulePermission.fromMap(Map<String, Object?> map) {
    return ModulePermission(
      moduleKey: map['module_key'] as String,
      canView: (map['can_view'] as int? ?? 0) == 1,
      canCreate: (map['can_create'] as int? ?? 0) == 1,
      canEdit: (map['can_edit'] as int? ?? 0) == 1,
      canDelete: (map['can_delete'] as int? ?? 0) == 1,
    );
  }

  ModulePermission copyWith({
    bool? canView,
    bool? canCreate,
    bool? canEdit,
    bool? canDelete,
  }) {
    return ModulePermission(
      moduleKey: moduleKey,
      canView: canView ?? this.canView,
      canCreate: canCreate ?? this.canCreate,
      canEdit: canEdit ?? this.canEdit,
      canDelete: canDelete ?? this.canDelete,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        moduleKey,
        canView,
        canCreate,
        canEdit,
        canDelete,
      ];
}

class AppRole extends Equatable {
  const AppRole({
    required this.id,
    required this.name,
    this.description,
    required this.isSystem,
    required this.permissions,
  });

  final int id;
  final String name;
  final String? description;
  final bool isSystem;
  final Map<String, ModulePermission> permissions;

  bool canView(String moduleKey) => permissions[moduleKey]?.canView ?? false;
  bool canCreate(String moduleKey) =>
      permissions[moduleKey]?.canCreate ?? false;
  bool canEdit(String moduleKey) => permissions[moduleKey]?.canEdit ?? false;
  bool canDelete(String moduleKey) =>
      permissions[moduleKey]?.canDelete ?? false;

  @override
  List<Object?> get props => <Object?>[id, name, description, isSystem, permissions];
}

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.username,
    required this.roleId,
    required this.roleName,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String fullName;
  final String username;
  final int roleId;
  final String roleName;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory AppUser.fromMap(Map<String, Object?> map) {
    return AppUser(
      id: map['id'] as int,
      fullName: map['full_name'] as String,
      username: map['username'] as String,
      roleId: map['role_id'] as int,
      roleName: map['role_name'] as String? ?? '',
      isActive: (map['is_active'] as int? ?? 1) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        fullName,
        username,
        roleId,
        roleName,
        isActive,
        createdAt,
        updatedAt,
      ];
}

class BusinessSettings extends Equatable {
  const BusinessSettings({
    required this.businessName,
    this.phoneNumber,
    this.address,
    required this.currencyCode,
    required this.languageCode,
    required this.themeMode,
    required this.allowNegativeStock,
    required this.reminderDaysBefore,
    required this.autoBackupEnabled,
    required this.autoBackupIntervalHours,
    this.lastBackupAt,
    required this.setupCompleted,
    this.rememberedUserId,
    this.lastUsername,
  });

  final String businessName;
  final String? phoneNumber;
  final String? address;
  final String currencyCode;
  final String languageCode;
  final String themeMode;
  final bool allowNegativeStock;
  final int reminderDaysBefore;
  final bool autoBackupEnabled;
  final int autoBackupIntervalHours;
  final DateTime? lastBackupAt;
  final bool setupCompleted;
  final int? rememberedUserId;
  final String? lastUsername;

  factory BusinessSettings.fromMap(Map<String, Object?> map) {
    final String? backupRaw = map['last_backup_at'] as String?;
    return BusinessSettings(
      businessName: map['business_name'] as String? ?? 'Wefcho',
      phoneNumber: map['phone_number'] as String?,
      address: map['address'] as String?,
      currencyCode: map['currency_code'] as String? ?? 'ETB',
      languageCode: map['language_code'] as String? ?? 'en',
      themeMode: map['theme_mode'] as String? ?? 'system',
      allowNegativeStock: (map['allow_negative_stock'] as int? ?? 0) == 1,
      reminderDaysBefore: map['reminder_days_before'] as int? ?? 1,
      autoBackupEnabled: (map['auto_backup_enabled'] as int? ?? 0) == 1,
      autoBackupIntervalHours: map['auto_backup_interval_hours'] as int? ?? 24,
      lastBackupAt: backupRaw != null ? DateTime.tryParse(backupRaw) : null,
      setupCompleted: (map['setup_completed'] as int? ?? 0) == 1,
      rememberedUserId: map['remembered_user_id'] as int?,
      lastUsername: map['last_username'] as String?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        businessName,
        phoneNumber,
        address,
        currencyCode,
        languageCode,
        themeMode,
        allowNegativeStock,
        reminderDaysBefore,
        autoBackupEnabled,
        autoBackupIntervalHours,
        lastBackupAt,
        setupCompleted,
        rememberedUserId,
        lastUsername,
      ];
}

class AuditLogEntry extends Equatable {
  const AuditLogEntry({
    required this.id,
    this.userId,
    this.username,
    required this.action,
    required this.entityType,
    this.entityId,
    this.details,
    required this.createdAt,
  });

  final int id;
  final int? userId;
  final String? username;
  final String action;
  final String entityType;
  final int? entityId;
  final String? details;
  final DateTime createdAt;

  factory AuditLogEntry.fromMap(Map<String, Object?> map) {
    return AuditLogEntry(
      id: map['id'] as int,
      userId: map['user_id'] as int?,
      username: map['username'] as String?,
      action: map['action'] as String,
      entityType: map['entity_type'] as String,
      entityId: map['entity_id'] as int?,
      details: map['details'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        userId,
        username,
        action,
        entityType,
        entityId,
        details,
        createdAt,
      ];
}
