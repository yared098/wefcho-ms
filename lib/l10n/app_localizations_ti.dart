// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tigrinya (`ti`).
class AppLocalizationsTi extends AppLocalizations {
  AppLocalizationsTi([String locale = 'ti']) : super(locale);

  @override
  String get appTitle => 'ወፍጮ-MS';

  @override
  String get appSubtitle => 'ምሕደራ መኽዘን፣ መሸጣን ልቓሕን';

  @override
  String get navDashboard => 'ዳሽቦርድ';

  @override
  String get navProducts => 'ፍርያት';

  @override
  String get navCategories => 'ምድባት';

  @override
  String get navWarehouse => 'መኽዘን';

  @override
  String get navStockMovements => 'ምንቅስቓስ ንብረት';

  @override
  String get navSales => 'መሸጣ';

  @override
  String get navCustomers => 'ዓማዊል';

  @override
  String get navCustomerCredits => 'ልቓሕ ዓማዊል';

  @override
  String get navPayments => 'ክፍሊታት';

  @override
  String get navReports => 'ጸብጻባት';

  @override
  String get navNotifications => 'መፍለጢታት';

  @override
  String get navUserManagement => 'ምሕደራ ተጠቀምቲ';

  @override
  String get navSettings => 'ቅንብራት';

  @override
  String get settingsTitle => 'ቅንብራት';

  @override
  String get settingsLanguage => 'ቋንቋ';

  @override
  String get settingsTheme => 'መልክዕ';

  @override
  String get themeLight => 'ብሩህ';

  @override
  String get themeDark => 'ጸልማት';

  @override
  String get themeSystem => 'ስርዓት';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String get languageOromo => 'Afaan Oromoo';

  @override
  String get languageSomali => 'Soomaali';

  @override
  String get languageTigrinya => 'ትግርኛ';

  @override
  String get offlineBadge => 'ካብ መስመር ወጻኢ • SQLite';

  @override
  String phasePlaceholderTitle(String section) {
    return '$section';
  }

  @override
  String get phasePlaceholderBody => 'እዚ ክፋል ኣብ ዝቕጽል ደረጃ ክትግበር እዩ።';

  @override
  String get commonSave => 'ኣቐምጥ';

  @override
  String get commonCancel => 'ሰርዝ';

  @override
  String get commonSearch => 'ድለ';

  @override
  String get commonLoading => 'ይጽዕን ኣሎ...';

  @override
  String get commonError => 'ጌጋ ተፈጢሩ';

  @override
  String get commonActions => 'ተግባራት';

  @override
  String get commonDelete => 'ኣጥፍእ';

  @override
  String get commonEdit => 'ኣርም';

  @override
  String get commonAdd => 'ወስኽ';

  @override
  String get commonClose => 'ዕጾ';

  @override
  String get commonConfirm => 'ኣረጋግጽ';

  @override
  String get commonYes => 'እወ';

  @override
  String get commonNo => 'ኣይፋል';

  @override
  String get validationRequired => 'እዚ ቦታ ክምላእ ኣለዎ';

  @override
  String get validationPhone => 'ቅኑዕ ቁጽሪ ስልኪ ኣእቱ';

  @override
  String validationMinLength(int count) {
    return 'ብውሑድ $count ፊደላት የድልዩ';
  }

  @override
  String get validationPasswordMismatch => 'መሕለፊ ቃላት ኣይሰማምዑን';

  @override
  String get setupWizardTitle => 'መጀመርታ ምድላው';

  @override
  String get setupWizardSubtitle => 'ናይ ንግዲ ሓበሬታን ሕሳብ ኣመሓዳርን ኣዳሉ';

  @override
  String get setupBusinessName => 'ስም ንግዲ';

  @override
  String get setupCurrency => 'ባጤራ';

  @override
  String get setupPhoneNumber => 'ስልኪ ንግዲ';

  @override
  String get setupAddressOptional => 'ኣድራሻ ንግዲ (ኣማራጺ)';

  @override
  String get setupAdminFullName => 'ምሉእ ስም ኣመሓዳሪ';

  @override
  String get setupConfirmPassword => 'መሕለፊ ቃል ኣረጋግጽ';

  @override
  String get setupCompleteButton => 'ምድላው ወድእ';

  @override
  String get authUsername => 'ስም ተጠቃሚ';

  @override
  String get authPassword => 'መሕለፊ ቃል';

  @override
  String get authSignInTitle => 'ንምቕጻል እቶ';

  @override
  String get authSignInButton => 'እቶ';

  @override
  String get authInvalidCredentials => 'ስም ተጠቃሚ ወይ መሕለፊ ቃል ጌጋ እዩ';

  @override
  String get authAccountDisabled => 'እዚ ሕሳብ ተዓጽዩ እዩ';

  @override
  String get authLogout => 'ውጻእ';

  @override
  String get authChangePassword => 'መሕለፊ ቃል ቀይር';

  @override
  String get authCurrentPassword => 'ናይ ሕጂ መሕለፊ ቃል';

  @override
  String get authNewPassword => 'ሓድሽ መሕለፊ ቃል';

  @override
  String get usersTabStaff => 'ሰራሕተኛታት';

  @override
  String get usersTabRoles => 'ግደን ፍቓድን';

  @override
  String get usersTabAuditLogs => 'መዝገብ ኦዲት';

  @override
  String get usersAddUser => 'ሰራሕተኛ ወስኽ';

  @override
  String get usersEditUser => 'ተጠቃሚ ኣርም';

  @override
  String get usersFullName => 'ምሉእ ስም';

  @override
  String get usersRole => 'ግደ';

  @override
  String get usersStatus => 'ኩነታት';

  @override
  String get usersActive => 'ንጡፍ';

  @override
  String get usersInactive => 'ዘይንጡፍ';

  @override
  String get usersResetPassword => 'መሕለፊ ቃል ዳግም ኣቐምጥ';

  @override
  String get auditTime => 'ግዜ';

  @override
  String get auditAction => 'ተግባር';

  @override
  String get auditDetails => 'ዝርዝር';
}
