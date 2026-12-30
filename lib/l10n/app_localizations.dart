import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';
import 'app_localizations_so.dart';
import 'app_localizations_ti.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
    Locale('om'),
    Locale('so'),
    Locale('ti'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Wefcho-MS'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Warehouse, Sales & Credit Management'**
  String get appSubtitle;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @navCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// No description provided for @navWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get navWarehouse;

  /// No description provided for @navStockMovements.
  ///
  /// In en, this message translates to:
  /// **'Stock Movements'**
  String get navStockMovements;

  /// No description provided for @navSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get navSales;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @navCustomerCredits.
  ///
  /// In en, this message translates to:
  /// **'Customer Credits'**
  String get navCustomerCredits;

  /// No description provided for @navPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get navPayments;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navUserManagement.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get navUserManagement;

  /// No description provided for @navPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get navPeople;

  /// No description provided for @navWorkers.
  ///
  /// In en, this message translates to:
  /// **'Workers'**
  String get navWorkers;

  /// No description provided for @peopleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage application accounts and employee records'**
  String get peopleSubtitle;

  /// No description provided for @peopleUsersTab.
  ///
  /// In en, this message translates to:
  /// **'Users & access'**
  String get peopleUsersTab;

  /// No description provided for @peopleWorkersTab.
  ///
  /// In en, this message translates to:
  /// **'Workers & attendance'**
  String get peopleWorkersTab;

  /// No description provided for @peopleAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this page.'**
  String get peopleAccessDenied;

  /// No description provided for @customerHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customer profiles, account balances, and credit payments'**
  String get customerHubSubtitle;

  /// No description provided for @customerHubAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to customer records.'**
  String get customerHubAccessDenied;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage app preferences, business details, and backups'**
  String get settingsSubtitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance & language'**
  String get settingsAppearance;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpTitle;

  /// No description provided for @helpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Contact me if you need help with the app.'**
  String get helpSubtitle;

  /// No description provided for @helpEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get helpEmail;

  /// No description provided for @helpPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get helpPhone;

  /// No description provided for @helpCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get helpCopied;

  /// No description provided for @helpCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy contact detail'**
  String get helpCopy;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageAmharic.
  ///
  /// In en, this message translates to:
  /// **'Amharic (አማርኛ)'**
  String get languageAmharic;

  /// No description provided for @languageOromo.
  ///
  /// In en, this message translates to:
  /// **'Afaan Oromo'**
  String get languageOromo;

  /// No description provided for @languageSomali.
  ///
  /// In en, this message translates to:
  /// **'Somali'**
  String get languageSomali;

  /// No description provided for @languageTigrinya.
  ///
  /// In en, this message translates to:
  /// **'Tigrinya (ትግርኛ)'**
  String get languageTigrinya;

  /// No description provided for @offlineBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode • Local SQLite'**
  String get offlineBadge;

  /// No description provided for @phasePlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'{section}'**
  String phasePlaceholderTitle(String section);

  /// No description provided for @phasePlaceholderBody.
  ///
  /// In en, this message translates to:
  /// **'Module ready for implementation in upcoming phase.'**
  String get phasePlaceholderBody;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get commonError;

  /// No description provided for @commonActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get commonActions;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get commonNotes;

  /// No description provided for @commonDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get commonDescription;

  /// No description provided for @commonStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get commonStatus;

  /// No description provided for @commonDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commonDate;

  /// No description provided for @commonTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get commonTotal;

  /// No description provided for @commonDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get commonDetails;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get validationRequired;

  /// No description provided for @validationPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get validationPhone;

  /// No description provided for @validationInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get validationInvalidNumber;

  /// No description provided for @validationMinLength.
  ///
  /// In en, this message translates to:
  /// **'Minimum {count} characters required'**
  String validationMinLength(int count);

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationPasswordMismatch;

  /// No description provided for @setupWizardTitle.
  ///
  /// In en, this message translates to:
  /// **'Initial Setup'**
  String get setupWizardTitle;

  /// No description provided for @setupWizardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure your business profile and administrator account'**
  String get setupWizardSubtitle;

  /// No description provided for @setupBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get setupBusinessName;

  /// No description provided for @setupCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get setupCurrency;

  /// No description provided for @setupPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Business Phone Number'**
  String get setupPhoneNumber;

  /// No description provided for @setupAddressOptional.
  ///
  /// In en, this message translates to:
  /// **'Business Address (Optional)'**
  String get setupAddressOptional;

  /// No description provided for @setupStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'App data location'**
  String get setupStorageTitle;

  /// No description provided for @setupStorageDefault.
  ///
  /// In en, this message translates to:
  /// **'Using the default app data folder'**
  String get setupStorageDefault;

  /// No description provided for @setupStorageChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get setupStorageChoose;

  /// No description provided for @setupStorageFolderInfo.
  ///
  /// In en, this message translates to:
  /// **'A Wefcho-MS folder will be created inside your selection.'**
  String get setupStorageFolderInfo;

  /// No description provided for @setupStorageAndroidInfo.
  ///
  /// In en, this message translates to:
  /// **'Android keeps live data in its protected app folder. Use Backup & Restore to save a copy where you choose.'**
  String get setupStorageAndroidInfo;

  /// No description provided for @cleanupTitle.
  ///
  /// In en, this message translates to:
  /// **'History cleanup'**
  String get cleanupTitle;

  /// No description provided for @cleanupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Remove old records and reclaim local database space.'**
  String get cleanupSubtitle;

  /// No description provided for @cleanupRetention.
  ///
  /// In en, this message translates to:
  /// **'Keep recent history'**
  String get cleanupRetention;

  /// No description provided for @cleanupOneMonth.
  ///
  /// In en, this message translates to:
  /// **'Older than 1 month'**
  String get cleanupOneMonth;

  /// No description provided for @cleanupThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'Older than 3 months'**
  String get cleanupThreeMonths;

  /// No description provided for @cleanupCustomDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a cutoff date'**
  String get cleanupCustomDate;

  /// No description provided for @cleanupChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Delete records before'**
  String get cleanupChooseDate;

  /// No description provided for @cleanupBenefits.
  ///
  /// In en, this message translates to:
  /// **'Benefits'**
  String get cleanupBenefits;

  /// No description provided for @cleanupBenefitsBody.
  ///
  /// In en, this message translates to:
  /// **'Can reduce database size and keep history lists shorter.'**
  String get cleanupBenefitsBody;

  /// No description provided for @cleanupRisks.
  ///
  /// In en, this message translates to:
  /// **'Risks'**
  String get cleanupRisks;

  /// No description provided for @cleanupRisksBody.
  ///
  /// In en, this message translates to:
  /// **'Deletion is permanent. Sales cleanup also removes linked credits and payments, including unpaid balances. Payment cleanup recalculates sale and credit balances. Clearing sales or stock movement history does not change current stock quantities. Export or back up records you may need first.'**
  String get cleanupRisksBody;

  /// No description provided for @cleanupReview.
  ///
  /// In en, this message translates to:
  /// **'Review records to delete'**
  String get cleanupReview;

  /// No description provided for @cleanupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm permanent cleanup'**
  String get cleanupConfirmTitle;

  /// No description provided for @cleanupAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'I understand these records cannot be restored from the app.'**
  String get cleanupAcknowledge;

  /// No description provided for @cleanupDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete selected history'**
  String get cleanupDelete;

  /// No description provided for @cleanupNoneSelected.
  ///
  /// In en, this message translates to:
  /// **'Select at least one history type.'**
  String get cleanupNoneSelected;

  /// No description provided for @cleanupNoRecords.
  ///
  /// In en, this message translates to:
  /// **'No matching records were found before this date.'**
  String get cleanupNoRecords;

  /// No description provided for @cleanupDone.
  ///
  /// In en, this message translates to:
  /// **'Selected history was deleted and the database compacted.'**
  String get cleanupDone;

  /// No description provided for @cleanupSalesDetails.
  ///
  /// In en, this message translates to:
  /// **'Sales (also removes linked credits and payments)'**
  String get cleanupSalesDetails;

  /// No description provided for @cleanupAuditLogs.
  ///
  /// In en, this message translates to:
  /// **'Audit logs'**
  String get cleanupAuditLogs;

  /// No description provided for @setupAdminFullName.
  ///
  /// In en, this message translates to:
  /// **'Administrator Full Name'**
  String get setupAdminFullName;

  /// No description provided for @setupConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get setupConfirmPassword;

  /// No description provided for @setupCompleteButton.
  ///
  /// In en, this message translates to:
  /// **'Complete Setup'**
  String get setupCompleteButton;

  /// No description provided for @authUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsername;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get authSignInTitle;

  /// No description provided for @authSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignInButton;

  /// No description provided for @authRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Keep me signed in'**
  String get authRememberMe;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid username or password'**
  String get authInvalidCredentials;

  /// No description provided for @authAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account is disabled'**
  String get authAccountDisabled;

  /// No description provided for @authLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get authLogout;

  /// No description provided for @authChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get authChangePassword;

  /// No description provided for @authCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get authCurrentPassword;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get authNewPassword;

  /// No description provided for @usersTabStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff Accounts'**
  String get usersTabStaff;

  /// No description provided for @usersTabRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles & Permissions'**
  String get usersTabRoles;

  /// No description provided for @usersTabAuditLogs.
  ///
  /// In en, this message translates to:
  /// **'Audit Logs'**
  String get usersTabAuditLogs;

  /// No description provided for @usersAddUser.
  ///
  /// In en, this message translates to:
  /// **'Add Staff User'**
  String get usersAddUser;

  /// No description provided for @usersEditUser.
  ///
  /// In en, this message translates to:
  /// **'Edit User'**
  String get usersEditUser;

  /// No description provided for @usersFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get usersFullName;

  /// No description provided for @usersRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get usersRole;

  /// No description provided for @usersStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get usersStatus;

  /// No description provided for @usersActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get usersActive;

  /// No description provided for @usersInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get usersInactive;

  /// No description provided for @usersResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get usersResetPassword;

  /// No description provided for @auditTime.
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get auditTime;

  /// No description provided for @auditAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get auditAction;

  /// No description provided for @auditDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get auditDetails;

  /// No description provided for @dashRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh Dashboard'**
  String get dashRefresh;

  /// No description provided for @dashRegisteredProducts.
  ///
  /// In en, this message translates to:
  /// **'Registered Products'**
  String get dashRegisteredProducts;

  /// No description provided for @dashTotalStockQty.
  ///
  /// In en, this message translates to:
  /// **'Total Stock Qty'**
  String get dashTotalStockQty;

  /// No description provided for @dashLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get dashLowStock;

  /// No description provided for @dashOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get dashOutOfStock;

  /// No description provided for @dashSalesToday.
  ///
  /// In en, this message translates to:
  /// **'Sales Today'**
  String get dashSalesToday;

  /// No description provided for @dashSalesMonth.
  ///
  /// In en, this message translates to:
  /// **'Sales This Month'**
  String get dashSalesMonth;

  /// No description provided for @dashTotalRevenue.
  ///
  /// In en, this message translates to:
  /// **'Total Revenue'**
  String get dashTotalRevenue;

  /// No description provided for @dashOutstandingCredit.
  ///
  /// In en, this message translates to:
  /// **'Outstanding Credit'**
  String get dashOutstandingCredit;

  /// No description provided for @dashPaymentsCollected.
  ///
  /// In en, this message translates to:
  /// **'Payments Collected'**
  String get dashPaymentsCollected;

  /// No description provided for @dashDailySalesChart.
  ///
  /// In en, this message translates to:
  /// **'Daily Sales'**
  String get dashDailySalesChart;

  /// No description provided for @dashTopProductsChart.
  ///
  /// In en, this message translates to:
  /// **'Top Product Sales'**
  String get dashTopProductsChart;

  /// No description provided for @dashRecentSales.
  ///
  /// In en, this message translates to:
  /// **'Recent Sales'**
  String get dashRecentSales;

  /// No description provided for @dashRecentMovements.
  ///
  /// In en, this message translates to:
  /// **'Recent Stock Movements'**
  String get dashRecentMovements;

  /// No description provided for @dashUpcomingDeadlines.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Payment Deadlines'**
  String get dashUpcomingDeadlines;

  /// No description provided for @dashNoSalesYet.
  ///
  /// In en, this message translates to:
  /// **'No sales data yet'**
  String get dashNoSalesYet;

  /// No description provided for @dashNoProductSales.
  ///
  /// In en, this message translates to:
  /// **'No product sales yet'**
  String get dashNoProductSales;

  /// No description provided for @dashNoRecentSales.
  ///
  /// In en, this message translates to:
  /// **'No recent sales'**
  String get dashNoRecentSales;

  /// No description provided for @dashNoMovements.
  ///
  /// In en, this message translates to:
  /// **'No stock movements'**
  String get dashNoMovements;

  /// No description provided for @dashNoDeadlines.
  ///
  /// In en, this message translates to:
  /// **'No pending credit deadlines'**
  String get dashNoDeadlines;

  /// No description provided for @prodName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get prodName;

  /// No description provided for @prodSku.
  ///
  /// In en, this message translates to:
  /// **'SKU / Code'**
  String get prodSku;

  /// No description provided for @prodBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode (Optional)'**
  String get prodBarcode;

  /// No description provided for @prodUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get prodUnit;

  /// No description provided for @prodPurchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase Price'**
  String get prodPurchasePrice;

  /// No description provided for @prodSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling Price'**
  String get prodSellingPrice;

  /// No description provided for @prodMinStock.
  ///
  /// In en, this message translates to:
  /// **'Min Stock Level'**
  String get prodMinStock;

  /// No description provided for @prodInitialQty.
  ///
  /// In en, this message translates to:
  /// **'Initial Qty'**
  String get prodInitialQty;

  /// No description provided for @prodStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get prodStock;

  /// No description provided for @prodSelectImage.
  ///
  /// In en, this message translates to:
  /// **'Select Image'**
  String get prodSelectImage;

  /// No description provided for @prodRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get prodRemoveImage;

  /// No description provided for @prodShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show Archived'**
  String get prodShowArchived;

  /// No description provided for @prodArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get prodArchived;

  /// No description provided for @prodUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get prodUncategorized;

  /// No description provided for @prodAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get prodAllCategories;

  /// No description provided for @prodNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get prodNoProducts;

  /// No description provided for @prodNoCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories found'**
  String get prodNoCategories;

  /// No description provided for @prodArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive Product'**
  String get prodArchiveTitle;

  /// No description provided for @prodDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Product'**
  String get prodDeleteTitle;

  /// No description provided for @whActiveProducts.
  ///
  /// In en, this message translates to:
  /// **'Active Products'**
  String get whActiveProducts;

  /// No description provided for @whTotalUnits.
  ///
  /// In en, this message translates to:
  /// **'Total Units'**
  String get whTotalUnits;

  /// No description provided for @whCostValuation.
  ///
  /// In en, this message translates to:
  /// **'Cost Valuation'**
  String get whCostValuation;

  /// No description provided for @whRetailValuation.
  ///
  /// In en, this message translates to:
  /// **'Retail Valuation'**
  String get whRetailValuation;

  /// No description provided for @whLowStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alerts'**
  String get whLowStockAlerts;

  /// No description provided for @whOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get whOutOfStock;

  /// No description provided for @whStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Stock Alerts'**
  String get whStockAlerts;

  /// No description provided for @whStockLevels.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Stock Levels'**
  String get whStockLevels;

  /// No description provided for @whStockIn.
  ///
  /// In en, this message translates to:
  /// **'Add Stock (Stock In)'**
  String get whStockIn;

  /// No description provided for @whStockOut.
  ///
  /// In en, this message translates to:
  /// **'Remove Stock (Stock Out)'**
  String get whStockOut;

  /// No description provided for @whReconciliation.
  ///
  /// In en, this message translates to:
  /// **'Stock Count / Reconciliation'**
  String get whReconciliation;

  /// No description provided for @whMovementType.
  ///
  /// In en, this message translates to:
  /// **'Movement Type'**
  String get whMovementType;

  /// No description provided for @whQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get whQuantity;

  /// No description provided for @whCountedQty.
  ///
  /// In en, this message translates to:
  /// **'Counted New Quantity'**
  String get whCountedQty;

  /// No description provided for @whReason.
  ///
  /// In en, this message translates to:
  /// **'Reason / Notes'**
  String get whReason;

  /// No description provided for @whIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get whIn;

  /// No description provided for @whOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get whOut;

  /// No description provided for @whCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get whCount;

  /// No description provided for @salesNewSale.
  ///
  /// In en, this message translates to:
  /// **'New Sale'**
  String get salesNewSale;

  /// No description provided for @salesHistory.
  ///
  /// In en, this message translates to:
  /// **'Sales History'**
  String get salesHistory;

  /// No description provided for @salesCurrentSale.
  ///
  /// In en, this message translates to:
  /// **'Current Sale'**
  String get salesCurrentSale;

  /// No description provided for @salesSelectProducts.
  ///
  /// In en, this message translates to:
  /// **'Select products to add'**
  String get salesSelectProducts;

  /// No description provided for @salesWalkInCustomer.
  ///
  /// In en, this message translates to:
  /// **'Walk-in Customer'**
  String get salesWalkInCustomer;

  /// No description provided for @salesCustomerRequiredCredit.
  ///
  /// In en, this message translates to:
  /// **'Customer (Required for credit)'**
  String get salesCustomerRequiredCredit;

  /// No description provided for @salesDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get salesDiscount;

  /// No description provided for @salesPaidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid Amount'**
  String get salesPaidAmount;

  /// No description provided for @salesPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get salesPaymentMethod;

  /// No description provided for @salesCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get salesCash;

  /// No description provided for @salesBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get salesBankTransfer;

  /// No description provided for @salesOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get salesOther;

  /// No description provided for @salesCreditReason.
  ///
  /// In en, this message translates to:
  /// **'Credit Reason'**
  String get salesCreditReason;

  /// No description provided for @salesCompleteSale.
  ///
  /// In en, this message translates to:
  /// **'Complete Sale'**
  String get salesCompleteSale;

  /// No description provided for @salesNoSales.
  ///
  /// In en, this message translates to:
  /// **'No sales recorded'**
  String get salesNoSales;

  /// No description provided for @salesReceiptNumber.
  ///
  /// In en, this message translates to:
  /// **'Receipt #'**
  String get salesReceiptNumber;

  /// No description provided for @custRegister.
  ///
  /// In en, this message translates to:
  /// **'Register Customer'**
  String get custRegister;

  /// No description provided for @custEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Customer'**
  String get custEdit;

  /// No description provided for @custPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get custPhone;

  /// No description provided for @custAddress.
  ///
  /// In en, this message translates to:
  /// **'Address (Optional)'**
  String get custAddress;

  /// No description provided for @custOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get custOutstanding;

  /// No description provided for @custViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get custViewProfile;

  /// No description provided for @custNoCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers registered'**
  String get custNoCustomers;

  /// No description provided for @custPrintStatement.
  ///
  /// In en, this message translates to:
  /// **'Print Statement'**
  String get custPrintStatement;

  /// No description provided for @custPurchasesTab.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get custPurchasesTab;

  /// No description provided for @custCreditsTab.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get custCreditsTab;

  /// No description provided for @custPaymentsTab.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get custPaymentsTab;

  /// No description provided for @creditStatus.
  ///
  /// In en, this message translates to:
  /// **'Credit Status'**
  String get creditStatus;

  /// No description provided for @creditUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get creditUnpaid;

  /// No description provided for @creditPartiallyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partially Paid'**
  String get creditPartiallyPaid;

  /// No description provided for @creditOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get creditOverdue;

  /// No description provided for @creditPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get creditPaid;

  /// No description provided for @creditDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get creditDueDate;

  /// No description provided for @creditRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get creditRecordPayment;

  /// No description provided for @creditNoCredits.
  ///
  /// In en, this message translates to:
  /// **'No credit transactions found'**
  String get creditNoCredits;

  /// No description provided for @payRecordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded By'**
  String get payRecordedBy;

  /// No description provided for @payReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get payReceipt;

  /// No description provided for @payNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded'**
  String get payNoPayments;

  /// No description provided for @repType.
  ///
  /// In en, this message translates to:
  /// **'Report Type'**
  String get repType;

  /// No description provided for @repSalesSummary.
  ///
  /// In en, this message translates to:
  /// **'Sales Summary'**
  String get repSalesSummary;

  /// No description provided for @repSalesByProduct.
  ///
  /// In en, this message translates to:
  /// **'Sales by Product'**
  String get repSalesByProduct;

  /// No description provided for @repInventoryValuation.
  ///
  /// In en, this message translates to:
  /// **'Inventory & Valuation'**
  String get repInventoryValuation;

  /// No description provided for @repCustomerCredits.
  ///
  /// In en, this message translates to:
  /// **'Customer Credits'**
  String get repCustomerCredits;

  /// No description provided for @repExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get repExportPdf;

  /// No description provided for @repExportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get repExportExcel;

  /// No description provided for @repExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get repExportCsv;

  /// No description provided for @repNoRecords.
  ///
  /// In en, this message translates to:
  /// **'No records for selected range'**
  String get repNoRecords;

  /// No description provided for @notifCheckReminders.
  ///
  /// In en, this message translates to:
  /// **'Check Reminders & Alerts'**
  String get notifCheckReminders;

  /// No description provided for @notifMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark All Read'**
  String get notifMarkAllRead;

  /// No description provided for @notifCopyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy Reminder Message'**
  String get notifCopyMessage;

  /// No description provided for @notifCopied.
  ///
  /// In en, this message translates to:
  /// **'Reminder message copied'**
  String get notifCopied;

  /// No description provided for @notifMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as Read'**
  String get notifMarkRead;

  /// No description provided for @notifEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notifEmpty;

  /// No description provided for @setBusinessConfig.
  ///
  /// In en, this message translates to:
  /// **'Business & Warehouse Configuration'**
  String get setBusinessConfig;

  /// No description provided for @setReminderDays.
  ///
  /// In en, this message translates to:
  /// **'Reminder Days Before Due'**
  String get setReminderDays;

  /// No description provided for @setAllowNegativeStock.
  ///
  /// In en, this message translates to:
  /// **'Allow Negative Stock on Sales'**
  String get setAllowNegativeStock;

  /// No description provided for @setAutoBackup.
  ///
  /// In en, this message translates to:
  /// **'Enable Automatic Backups'**
  String get setAutoBackup;

  /// No description provided for @setSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get setSaved;

  /// No description provided for @setBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Database Backup & Restore'**
  String get setBackupTitle;

  /// No description provided for @setNoBackupYet.
  ///
  /// In en, this message translates to:
  /// **'No backup created yet'**
  String get setNoBackupYet;

  /// No description provided for @setCreateBackup.
  ///
  /// In en, this message translates to:
  /// **'Create Backup'**
  String get setCreateBackup;

  /// No description provided for @setExportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export Backup to Folder'**
  String get setExportBackup;

  /// No description provided for @setRestoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from Backup'**
  String get setRestoreBackup;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en', 'om', 'so', 'ti'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'om':
      return AppLocalizationsOm();
    case 'so':
      return AppLocalizationsSo();
    case 'ti':
      return AppLocalizationsTi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
