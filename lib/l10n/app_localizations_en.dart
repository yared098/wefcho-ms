// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Wefcho-MS';

  @override
  String get appSubtitle => 'Warehouse, Sales & Credit Management';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navProducts => 'Products';

  @override
  String get navCategories => 'Categories';

  @override
  String get navWarehouse => 'Warehouse';

  @override
  String get navStockMovements => 'Stock Movements';

  @override
  String get navSales => 'Sales';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navCustomerCredits => 'Customer Credits';

  @override
  String get navPayments => 'Payments';

  @override
  String get navReports => 'Reports';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navUserManagement => 'User Management';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageAmharic => 'Amharic (አማርኛ)';

  @override
  String get languageOromo => 'Afaan Oromo';

  @override
  String get languageSomali => 'Somali';

  @override
  String get languageTigrinya => 'Tigrinya (ትግርኛ)';

  @override
  String get offlineBadge => 'Offline Mode • Local SQLite';

  @override
  String phasePlaceholderTitle(String section) {
    return '$section';
  }

  @override
  String get phasePlaceholderBody =>
      'Module ready for implementation in upcoming phase.';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonError => 'An error occurred';

  @override
  String get commonActions => 'Actions';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonClose => 'Close';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationPhone => 'Enter a valid phone number';

  @override
  String validationMinLength(int count) {
    return 'Minimum $count characters required';
  }

  @override
  String get validationPasswordMismatch => 'Passwords do not match';

  @override
  String get setupWizardTitle => 'Initial Setup';

  @override
  String get setupWizardSubtitle =>
      'Configure your business profile and administrator account';

  @override
  String get setupBusinessName => 'Business Name';

  @override
  String get setupCurrency => 'Currency';

  @override
  String get setupPhoneNumber => 'Business Phone Number';

  @override
  String get setupAddressOptional => 'Business Address (Optional)';

  @override
  String get setupAdminFullName => 'Administrator Full Name';

  @override
  String get setupConfirmPassword => 'Confirm Password';

  @override
  String get setupCompleteButton => 'Complete Setup';

  @override
  String get authUsername => 'Username';

  @override
  String get authPassword => 'Password';

  @override
  String get authSignInTitle => 'Sign in to continue';

  @override
  String get authSignInButton => 'Sign In';

  @override
  String get authInvalidCredentials => 'Invalid username or password';

  @override
  String get authAccountDisabled => 'This account is disabled';

  @override
  String get authLogout => 'Logout';

  @override
  String get authChangePassword => 'Change Password';

  @override
  String get authCurrentPassword => 'Current Password';

  @override
  String get authNewPassword => 'New Password';

  @override
  String get usersTabStaff => 'Staff Accounts';

  @override
  String get usersTabRoles => 'Roles & Permissions';

  @override
  String get usersTabAuditLogs => 'Audit Logs';

  @override
  String get usersAddUser => 'Add Staff User';

  @override
  String get usersEditUser => 'Edit User';

  @override
  String get usersFullName => 'Full Name';

  @override
  String get usersRole => 'Role';

  @override
  String get usersStatus => 'Status';

  @override
  String get usersActive => 'Active';

  @override
  String get usersInactive => 'Inactive';

  @override
  String get usersResetPassword => 'Reset Password';

  @override
  String get auditTime => 'Timestamp';

  @override
  String get auditAction => 'Action';

  @override
  String get auditDetails => 'Details';
}
