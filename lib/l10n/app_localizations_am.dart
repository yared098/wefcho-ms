// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => 'ወፍጮ-MS';

  @override
  String get appSubtitle => 'የመጋዘን፣ የሽያጭ እና የብድር አስተዳደር';

  @override
  String get navDashboard => 'ዳሽቦርድ';

  @override
  String get navProducts => 'ምርቶች';

  @override
  String get navCategories => 'ምድቦች';

  @override
  String get navWarehouse => 'መጋዘን';

  @override
  String get navStockMovements => 'የክምችት እንቅስቃሴ';

  @override
  String get navSales => 'ሽያጭ';

  @override
  String get navCustomers => 'ደንበኞች';

  @override
  String get navCustomerCredits => 'የደንበኞች ብድር';

  @override
  String get navPayments => 'ክፍያዎች';

  @override
  String get navReports => 'ሪፖርቶች';

  @override
  String get navNotifications => 'ማሳወቂያዎች';

  @override
  String get navUserManagement => 'የተጠቃሚዎች አስተዳደር';

  @override
  String get navSettings => 'ቅንብሮች';

  @override
  String get settingsTitle => 'ቅንብሮች';

  @override
  String get settingsLanguage => 'ቋንቋ';

  @override
  String get settingsTheme => 'ገጽታ';

  @override
  String get themeLight => 'ብርሃን';

  @override
  String get themeDark => 'ጨለማ';

  @override
  String get themeSystem => 'የስርዓት';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String get languageOromo => 'Afaan Oromo';

  @override
  String get languageSomali => 'Soomaali';

  @override
  String get languageTigrinya => 'ትግርኛ';

  @override
  String get offlineBadge => 'ከመስመር ውጭ • SQLite';

  @override
  String phasePlaceholderTitle(String section) {
    return '$section';
  }

  @override
  String get phasePlaceholderBody => 'ይህ ክፍል በሚቀጥለው ደረጃ ይተገበራል።';

  @override
  String get commonSave => 'አስቀምጥ';

  @override
  String get commonCancel => 'ሰርዝ';

  @override
  String get commonSearch => 'ፈልግ';

  @override
  String get commonLoading => 'በመጫን ላይ...';

  @override
  String get commonError => 'ስህተት ተከስቷል';

  @override
  String get commonActions => 'ድርጊቶች';

  @override
  String get commonDelete => 'አጥፋ';

  @override
  String get commonEdit => 'አርትዕ';

  @override
  String get commonAdd => 'ጨምር';

  @override
  String get commonClose => 'ዝጋ';

  @override
  String get commonConfirm => 'አረጋግጥ';

  @override
  String get commonYes => 'አዎ';

  @override
  String get commonNo => 'አይ';

  @override
  String get validationRequired => 'ይህ መስክ ያስፈልጋል';

  @override
  String get validationPhone => 'ትክክለኛ ስልክ ቁጥር ያስገቡ';

  @override
  String validationMinLength(int count) {
    return 'ቢያንስ $count ቁምፊዎች ያስፈልጋሉ';
  }

  @override
  String get validationPasswordMismatch => 'የይለፍ ቃሎች አይዛመዱም';

  @override
  String get setupWizardTitle => 'የመጀመሪያ ዝግጅት';

  @override
  String get setupWizardSubtitle => 'የንግድ መረጃ እና የአስተዳዳሪ መለያ ያዋቅሩ';

  @override
  String get setupBusinessName => 'የንግድ ስም';

  @override
  String get setupCurrency => 'ምንዛሬ';

  @override
  String get setupPhoneNumber => 'የንግድ ስልክ ቁጥር';

  @override
  String get setupAddressOptional => 'የንግድ አድራሻ (አማራጭ)';

  @override
  String get setupAdminFullName => 'የአስተዳዳሪ ሙሉ ስም';

  @override
  String get setupConfirmPassword => 'የይለፍ ቃል አረጋግጥ';

  @override
  String get setupCompleteButton => 'ዝግጅቱን ጨርስ';

  @override
  String get authUsername => 'የተጠቃሚ ስም';

  @override
  String get authPassword => 'የይለፍ ቃል';

  @override
  String get authSignInTitle => 'ለመቀጠል ይግቡ';

  @override
  String get authSignInButton => 'ግባ';

  @override
  String get authInvalidCredentials => 'የተጠቃሚ ስም ወይም የይለፍ ቃል የተሳሳተ ነው';

  @override
  String get authAccountDisabled => 'ይህ መለያ ታግዷል';

  @override
  String get authLogout => 'ውጣ';

  @override
  String get authChangePassword => 'የይለፍ ቃል ቀይር';

  @override
  String get authCurrentPassword => 'የአሁኑ የይለፍ ቃል';

  @override
  String get authNewPassword => 'አዲስ የይለፍ ቃል';

  @override
  String get usersTabStaff => 'የሰራተኞች መለያ';

  @override
  String get usersTabRoles => 'ሚናዎች እና ፈቃዶች';

  @override
  String get usersTabAuditLogs => 'የኦዲት መዝገብ';

  @override
  String get usersAddUser => 'ሰራተኛ ጨምር';

  @override
  String get usersEditUser => 'ተጠቃሚ አርትዕ';

  @override
  String get usersFullName => 'ሙሉ ስም';

  @override
  String get usersRole => 'ሚና';

  @override
  String get usersStatus => 'ሁኔታ';

  @override
  String get usersActive => 'ንቁ';

  @override
  String get usersInactive => 'የተዘጋ';

  @override
  String get usersResetPassword => 'የይለፍ ቃል ዳግም አስጀምር';

  @override
  String get auditTime => 'ጊዜ';

  @override
  String get auditAction => 'ድርጊት';

  @override
  String get auditDetails => 'ዝርዝር';
}
