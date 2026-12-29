import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:wefcho_ms/core/constants/app_modules.dart';
import 'package:wefcho_ms/core/database/app_database.dart';
import 'package:wefcho_ms/core/security/password_hasher.dart';
import 'package:wefcho_ms/features/auth/data/repositories/auth_repository.dart';
import 'package:wefcho_ms/features/auth/domain/entities/auth_entities.dart';

void main() {
  test('PasswordHasher verifies matching and rejects wrong passwords', () {
    final String salt = PasswordHasher.generateSalt();
    final String hash = PasswordHasher.hashPassword('Secret123', salt);
    expect(
      PasswordHasher.verifyPassword(
        password: 'Secret123',
        salt: salt,
        expectedHash: hash,
      ),
      isTrue,
    );
    expect(
      PasswordHasher.verifyPassword(
        password: 'WrongPassword',
        salt: salt,
        expectedHash: hash,
      ),
      isFalse,
    );
  });

  test('AuthRepository completes setup, authenticates, and manages users',
      () async {
    final AppDatabase db = await AppDatabase.open(path: inMemoryDatabasePath);
    final AuthRepository repo = AuthRepository(db);

    final BusinessSettings initial = await repo.getBusinessSettings();
    expect(initial.setupCompleted, isFalse);

    final AuthSession setupSession = await repo.completeInitialSetup(
      businessName: 'Wefcho Grain',
      adminFullName: 'Abebe Bikila',
      username: 'admin',
      password: 'Password123',
      phoneNumber: '0911223344',
      address: 'Addis Ababa',
      currencyCode: 'ETB',
    );
    expect(setupSession.settings.setupCompleted, isTrue);
    expect(setupSession.settings.businessName, 'Wefcho Grain');
    expect(setupSession.role.name, 'Administrator');
    expect(setupSession.role.canDelete(AppModules.products), isTrue);

    final AuthSession loggedIn = await repo.login(
      username: 'admin',
      password: 'Password123',
      rememberMe: true,
    );
    expect(loggedIn.user.username, 'admin');
    expect(loggedIn.settings.rememberedUserId, loggedIn.user.id);
    expect(loggedIn.settings.lastUsername, 'admin');

    final AuthSession? restored = await repo.restoreRememberedSession();
    expect(restored?.user.id, loggedIn.user.id);

    await repo.clearRememberedSession();
    expect(await repo.restoreRememberedSession(), isNull);

    expect(
      () => repo.login(username: 'admin', password: 'wrong'),
      throwsA(isA<AuthException>()),
    );

    final List<AppRole> roles = await repo.listRoles();
    expect(roles.length, 4);

    final AppRole salesRole =
        roles.firstWhere((AppRole r) => r.name == 'Salesperson');
    final AppUser staff = await repo.createUser(
      fullName: 'Kebede',
      username: 'kebede',
      password: 'StaffPass1',
      roleId: salesRole.id,
      actorUserId: setupSession.user.id,
    );
    expect(staff.roleName, 'Salesperson');

    await repo.changePassword(
      userId: staff.id,
      currentPassword: 'StaffPass1',
      newPassword: 'StaffPass2',
    );
    final AuthSession staffSession = await repo.login(
      username: 'kebede',
      password: 'StaffPass2',
    );
    expect(staffSession.role.canView(AppModules.sales), isTrue);
    expect(staffSession.role.canView(AppModules.userManagement), isFalse);

    final List<AuditLogEntry> logs = await repo.listAuditLogs();
    expect(logs.isNotEmpty, isTrue);

    await db.close();
  });
}
