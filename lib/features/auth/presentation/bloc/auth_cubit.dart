import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/auth_repository.dart';
import '../../domain/entities/auth_entities.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => <Object?>[];
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthNeedsSetup extends AuthState {
  const AuthNeedsSetup();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({required this.settings});

  final BusinessSettings settings;

  @override
  List<Object?> get props => <Object?>[settings];
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required this.user,
    required this.role,
    required this.settings,
  });

  final AppUser user;
  final AppRole role;
  final BusinessSettings settings;

  bool canView(String moduleKey) => role.canView(moduleKey);
  bool canCreate(String moduleKey) => role.canCreate(moduleKey);
  bool canEdit(String moduleKey) => role.canEdit(moduleKey);
  bool canDelete(String moduleKey) => role.canDelete(moduleKey);

  @override
  List<Object?> get props => <Object?>[user, role, settings];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthLoading());

  final AuthRepository _repository;

  Future<void> initialize() async {
    emit(const AuthLoading());
    final BusinessSettings settings = await _repository.getBusinessSettings();
    if (!settings.setupCompleted) {
      emit(const AuthNeedsSetup());
      return;
    }
    final AuthSession? remembered =
        await _repository.restoreRememberedSession();
    if (remembered != null) {
      emit(
        AuthAuthenticated(
          user: remembered.user,
          role: remembered.role,
          settings: remembered.settings,
        ),
      );
    } else {
      emit(AuthUnauthenticated(settings: settings));
    }
  }

  Future<void> completeInitialSetup({
    required String businessName,
    required String adminFullName,
    required String username,
    required String password,
    required String phoneNumber,
    String? address,
    required String currencyCode,
  }) async {
    final AuthSession session = await _repository.completeInitialSetup(
      businessName: businessName,
      adminFullName: adminFullName,
      username: username,
      password: password,
      phoneNumber: phoneNumber,
      address: address,
      currencyCode: currencyCode,
    );
    emit(
      AuthAuthenticated(
        user: session.user,
        role: session.role,
        settings: session.settings,
      ),
    );
  }

  Future<void> login({
    required String username,
    required String password,
    bool rememberMe = true,
  }) async {
    final AuthSession session = await _repository.login(
      username: username,
      password: password,
      rememberMe: rememberMe,
    );
    emit(
      AuthAuthenticated(
        user: session.user,
        role: session.role,
        settings: session.settings,
      ),
    );
  }

  Future<void> logout() async {
    final AuthState current = state;
    await _repository.clearRememberedSession();
    final BusinessSettings settings = await _repository.getBusinessSettings();
    if (current is AuthAuthenticated) {
      await _repository.logAudit(
        userId: current.user.id,
        action: 'LOGOUT',
        entityType: 'user',
        entityId: current.user.id,
        details: 'User ${current.user.username} signed out',
      );
    }
    emit(AuthUnauthenticated(settings: settings));
  }

  Future<void> refreshSettings() async {
    final AuthState current = state;
    final BusinessSettings settings = await _repository.getBusinessSettings();
    if (current is AuthAuthenticated) {
      final AppRole updatedRole =
          (await _repository.getRoleById(current.role.id)) ?? current.role;
      emit(
        AuthAuthenticated(
          user: current.user,
          role: updatedRole,
          settings: settings,
        ),
      );
    } else if (current is AuthUnauthenticated) {
      emit(AuthUnauthenticated(settings: settings));
    }
  }
}
