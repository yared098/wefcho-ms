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
  String get navPeople => 'People';

  @override
  String get navWorkers => 'Workers';

  @override
  String get peopleSubtitle =>
      'Manage application accounts and employee records';

  @override
  String get peopleUsersTab => 'Users & access';

  @override
  String get peopleWorkersTab => 'Workers & attendance';

  @override
  String get peopleAccessDenied => 'You do not have access to this page.';

  @override
  String get customerHubSubtitle =>
      'Customer profiles, account balances, and credit payments';

  @override
  String get customerHubAccessDenied =>
      'You do not have access to customer records.';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle =>
      'Manage app preferences, business details, and backups';

  @override
  String get settingsAppearance => 'Appearance & language';

  @override
  String get helpTitle => 'Help & support';

  @override
  String get helpSubtitle => 'Contact me if you need help with the app.';

  @override
  String get helpEmail => 'Email';

  @override
  String get helpPhone => 'Phone';

  @override
  String get helpCopied => 'Copied to clipboard';

  @override
  String get helpCopy => 'Copy contact detail';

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
  String get commonClear => 'Clear';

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
  String get commonRefresh => 'Refresh';

  @override
  String get commonAll => 'All';

  @override
  String get commonNotes => 'Notes';

  @override
  String get commonDescription => 'Description';

  @override
  String get commonStatus => 'Status';

  @override
  String get commonDate => 'Date';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonDetails => 'Details';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationPhone => 'Enter a valid phone number';

  @override
  String get validationInvalidNumber => 'Enter a valid number';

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
  String get setupStorageTitle => 'App data location';

  @override
  String get setupStorageDefault => 'Using the default app data folder';

  @override
  String get setupStorageChoose => 'Choose folder';

  @override
  String get setupStorageFolderInfo =>
      'A Wefcho-MS folder will be created inside your selection.';

  @override
  String get setupStorageAndroidInfo =>
      'Android keeps live data in its protected app folder. Use Backup & Restore to save a copy where you choose.';

  @override
  String get cleanupTitle => 'History cleanup';

  @override
  String get cleanupSubtitle =>
      'Remove old records and reclaim local database space.';

  @override
  String get cleanupRetention => 'Keep recent history';

  @override
  String get cleanupOneMonth => 'Older than 1 month';

  @override
  String get cleanupThreeMonths => 'Older than 3 months';

  @override
  String get cleanupCustomDate => 'Choose a cutoff date';

  @override
  String get cleanupChooseDate => 'Delete records before';

  @override
  String get cleanupBenefits => 'Benefits';

  @override
  String get cleanupBenefitsBody =>
      'Can reduce database size and keep history lists shorter.';

  @override
  String get cleanupRisks => 'Risks';

  @override
  String get cleanupRisksBody =>
      'Deletion is permanent. Sales cleanup also removes linked credits and payments, including unpaid balances. Payment cleanup recalculates sale and credit balances. Clearing sales or stock movement history does not change current stock quantities. Export or back up records you may need first.';

  @override
  String get cleanupReview => 'Review records to delete';

  @override
  String get cleanupConfirmTitle => 'Confirm permanent cleanup';

  @override
  String get cleanupAcknowledge =>
      'I understand these records cannot be restored from the app.';

  @override
  String get cleanupDelete => 'Delete selected history';

  @override
  String get cleanupNoneSelected => 'Select at least one history type.';

  @override
  String get cleanupNoRecords =>
      'No matching records were found before this date.';

  @override
  String get cleanupDone =>
      'Selected history was deleted and the database compacted.';

  @override
  String get cleanupSalesDetails =>
      'Sales (also removes linked credits and payments)';

  @override
  String get cleanupAuditLogs => 'Audit logs';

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
  String get authRememberMe => 'Keep me signed in';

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

  @override
  String get dashRefresh => 'Refresh Dashboard';

  @override
  String get dashRegisteredProducts => 'Registered Products';

  @override
  String get dashTotalStockQty => 'Total Stock Qty';

  @override
  String get dashLowStock => 'Low Stock';

  @override
  String get dashOutOfStock => 'Out of Stock';

  @override
  String get dashSalesToday => 'Sales Today';

  @override
  String get dashSalesMonth => 'Sales This Month';

  @override
  String get dashTotalRevenue => 'Total Revenue';

  @override
  String get dashOutstandingCredit => 'Outstanding Credit';

  @override
  String get dashPaymentsCollected => 'Payments Collected';

  @override
  String get dashDailySalesChart => 'Daily Sales';

  @override
  String get dashTopProductsChart => 'Top Product Sales';

  @override
  String get dashRecentSales => 'Recent Sales';

  @override
  String get dashRecentMovements => 'Recent Stock Movements';

  @override
  String get dashUpcomingDeadlines => 'Upcoming Payment Deadlines';

  @override
  String get dashNoSalesYet => 'No sales data yet';

  @override
  String get dashNoProductSales => 'No product sales yet';

  @override
  String get dashNoRecentSales => 'No recent sales';

  @override
  String get dashNoMovements => 'No stock movements';

  @override
  String get dashNoDeadlines => 'No pending credit deadlines';

  @override
  String get prodName => 'Product Name';

  @override
  String get prodSku => 'SKU / Code';

  @override
  String get prodBarcode => 'Barcode (Optional)';

  @override
  String get prodUnit => 'Unit';

  @override
  String get prodPurchasePrice => 'Purchase Price';

  @override
  String get prodSellingPrice => 'Selling Price';

  @override
  String get prodMinStock => 'Min Stock Level';

  @override
  String get prodInitialQty => 'Initial Qty';

  @override
  String get prodStock => 'Stock';

  @override
  String get prodSelectImage => 'Select Image';

  @override
  String get prodRemoveImage => 'Remove';

  @override
  String get prodShowArchived => 'Show Archived';

  @override
  String get prodArchived => 'Archived';

  @override
  String get prodUncategorized => 'Uncategorized';

  @override
  String get prodAllCategories => 'All Categories';

  @override
  String get prodNoProducts => 'No products found';

  @override
  String get prodNoCategories => 'No categories found';

  @override
  String get prodArchiveTitle => 'Archive Product';

  @override
  String get prodDeleteTitle => 'Delete Product';

  @override
  String get whActiveProducts => 'Active Products';

  @override
  String get whTotalUnits => 'Total Units';

  @override
  String get whCostValuation => 'Cost Valuation';

  @override
  String get whRetailValuation => 'Retail Valuation';

  @override
  String get whLowStockAlerts => 'Low Stock Alerts';

  @override
  String get whOutOfStock => 'Out of Stock';

  @override
  String get whStockAlerts => 'Stock Alerts';

  @override
  String get whStockLevels => 'Warehouse Stock Levels';

  @override
  String get whStockIn => 'Add Stock (Stock In)';

  @override
  String get whStockOut => 'Remove Stock (Stock Out)';

  @override
  String get whReconciliation => 'Stock Count / Reconciliation';

  @override
  String get whMovementType => 'Movement Type';

  @override
  String get whQuantity => 'Quantity';

  @override
  String get whCountedQty => 'Counted New Quantity';

  @override
  String get whReason => 'Reason / Notes';

  @override
  String get whIn => 'In';

  @override
  String get whOut => 'Out';

  @override
  String get whCount => 'Count';

  @override
  String get salesNewSale => 'New Sale';

  @override
  String get salesHistory => 'Sales History';

  @override
  String get salesCurrentSale => 'Current Sale';

  @override
  String get salesSelectProducts => 'Select products to add';

  @override
  String get salesWalkInCustomer => 'Walk-in Customer';

  @override
  String get salesCustomerRequiredCredit => 'Customer (Required for credit)';

  @override
  String get salesDiscount => 'Discount';

  @override
  String get salesPaidAmount => 'Paid Amount';

  @override
  String get salesPaymentMethod => 'Payment Method';

  @override
  String get salesCash => 'Cash';

  @override
  String get salesBankTransfer => 'Bank Transfer';

  @override
  String get salesOther => 'Other';

  @override
  String get salesCreditReason => 'Credit Reason';

  @override
  String get salesCompleteSale => 'Complete Sale';

  @override
  String get salesNoSales => 'No sales recorded';

  @override
  String get salesReceiptNumber => 'Receipt #';

  @override
  String get custRegister => 'Register Customer';

  @override
  String get custEdit => 'Edit Customer';

  @override
  String get custPhone => 'Phone Number';

  @override
  String get custAddress => 'Address (Optional)';

  @override
  String get custOutstanding => 'Outstanding';

  @override
  String get custViewProfile => 'View Profile';

  @override
  String get custNoCustomers => 'No customers registered';

  @override
  String get custPrintStatement => 'Print Statement';

  @override
  String get custPurchasesTab => 'Purchases';

  @override
  String get custCreditsTab => 'Credits';

  @override
  String get custPaymentsTab => 'Payments';

  @override
  String get creditStatus => 'Credit Status';

  @override
  String get creditUnpaid => 'Unpaid';

  @override
  String get creditPartiallyPaid => 'Partially Paid';

  @override
  String get creditOverdue => 'Overdue';

  @override
  String get creditPaid => 'Paid';

  @override
  String get creditDueDate => 'Due Date';

  @override
  String get creditRecordPayment => 'Record Payment';

  @override
  String get creditNoCredits => 'No credit transactions found';

  @override
  String get payRecordedBy => 'Recorded By';

  @override
  String get payReceipt => 'Receipt';

  @override
  String get payNoPayments => 'No payments recorded';

  @override
  String get repType => 'Report Type';

  @override
  String get repSalesSummary => 'Sales Summary';

  @override
  String get repSalesByProduct => 'Sales by Product';

  @override
  String get repInventoryValuation => 'Inventory & Valuation';

  @override
  String get repCustomerCredits => 'Customer Credits';

  @override
  String get repExportPdf => 'Export PDF';

  @override
  String get repExportExcel => 'Export Excel';

  @override
  String get repExportCsv => 'Export CSV';

  @override
  String get repNoRecords => 'No records for selected range';

  @override
  String get notifCheckReminders => 'Check Reminders & Alerts';

  @override
  String get notifMarkAllRead => 'Mark All Read';

  @override
  String get notifCopyMessage => 'Copy Reminder Message';

  @override
  String get notifCopied => 'Reminder message copied';

  @override
  String get notifMarkRead => 'Mark as Read';

  @override
  String get notifEmpty => 'No notifications';

  @override
  String get setBusinessConfig => 'Business & Warehouse Configuration';

  @override
  String get setReminderDays => 'Reminder Days Before Due';

  @override
  String get setAllowNegativeStock => 'Allow Negative Stock on Sales';

  @override
  String get setAutoBackup => 'Enable Automatic Backups';

  @override
  String get setSaved => 'Settings saved';

  @override
  String get setBackupTitle => 'Database Backup & Restore';

  @override
  String get setNoBackupYet => 'No backup created yet';

  @override
  String get setCreateBackup => 'Create Backup';

  @override
  String get setExportBackup => 'Export Backup to Folder';

  @override
  String get setRestoreBackup => 'Restore from Backup';
}
