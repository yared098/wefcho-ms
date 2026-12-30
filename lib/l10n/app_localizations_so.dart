// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Somali (`so`).
class AppLocalizationsSo extends AppLocalizations {
  AppLocalizationsSo([String locale = 'so']) : super(locale);

  @override
  String get appTitle => 'Wefcho-MS';

  @override
  String get appSubtitle => 'Maamulka Bakhaarka, Iibka iyo Deynta';

  @override
  String get navDashboard => 'Sabuuradda';

  @override
  String get navProducts => 'Alaabta';

  @override
  String get navCategories => 'Qaybaha';

  @override
  String get navWarehouse => 'Bakhaarka';

  @override
  String get navStockMovements => 'Dhaqdhaqaaqa Kaydka';

  @override
  String get navSales => 'Iibka';

  @override
  String get navCustomers => 'Macaamiisha';

  @override
  String get navCustomerCredits => 'Deynta Macaamiisha';

  @override
  String get navPayments => 'Lacag Bixinta';

  @override
  String get navReports => 'Warbixinada';

  @override
  String get navNotifications => 'Ogeysiisyada';

  @override
  String get navUserManagement => 'Maamulka Isticmaalayaasha';

  @override
  String get navPeople => 'Shaqaalaha';

  @override
  String get navWorkers => 'Shaqaalaha';

  @override
  String get peopleSubtitle =>
      'Maamul akoonnada app-ka iyo diiwaannada shaqaalaha';

  @override
  String get peopleUsersTab => 'Isticmaalayaasha iyo oggolaanshaha';

  @override
  String get peopleWorkersTab => 'Shaqaalaha iyo xaadiritaanka';

  @override
  String get peopleAccessDenied => 'Ma lihid oggolaansho aad boggan ku gasho.';

  @override
  String get customerHubSubtitle =>
      'Macluumaadka macaamiisha, hadhaaga akoonnada iyo bixinta deynta';

  @override
  String get customerHubAccessDenied =>
      'Ma lihid oggolaansho aad ku aragto diiwaannada macaamiisha.';

  @override
  String get navSettings => 'Dejinta';

  @override
  String get settingsTitle => 'Dejinta';

  @override
  String get settingsSubtitle =>
      'Maamul doorbidyada app-ka, faahfaahinta ganacsiga iyo kaydka';

  @override
  String get settingsAppearance => 'Muuqaalka iyo luqadda';

  @override
  String get helpTitle => 'Caawimaad iyo taageero';

  @override
  String get helpSubtitle =>
      'I soo xiriir haddii aad u baahan tahay caawimaad app-ka.';

  @override
  String get helpEmail => 'Iimayl';

  @override
  String get helpPhone => 'Telefoon';

  @override
  String get helpCopied => 'Waxaa lagu koobiyeeyay sabuuradda';

  @override
  String get helpCopy => 'Koobiyee faahfaahinta xiriirka';

  @override
  String get settingsLanguage => 'Luqadda';

  @override
  String get settingsTheme => 'Muuqaalka';

  @override
  String get themeLight => 'Iftiin';

  @override
  String get themeDark => 'Madow';

  @override
  String get themeSystem => 'Nidaamka';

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
  String get offlineBadge => 'Offline • SQLite';

  @override
  String phasePlaceholderTitle(String section) {
    return '$section';
  }

  @override
  String get phasePlaceholderBody => 'Qaybtan waxaa la dhisayaa wejiga xiga.';

  @override
  String get commonSave => 'Kaydi';

  @override
  String get commonCancel => 'Jooji';

  @override
  String get commonClear => 'Nadiifi';

  @override
  String get commonSearch => 'Raadi';

  @override
  String get commonLoading => 'Waa la soo rarayaa...';

  @override
  String get commonError => 'Khalad ayaa dhacay';

  @override
  String get commonActions => 'Ficilada';

  @override
  String get commonDelete => 'Tirtir';

  @override
  String get commonEdit => 'Wax ka beddel';

  @override
  String get commonAdd => 'Ku dar';

  @override
  String get commonClose => 'Xir';

  @override
  String get commonConfirm => 'Xaqiiji';

  @override
  String get commonYes => 'Haa';

  @override
  String get commonNo => 'Maya';

  @override
  String get commonRefresh => 'Cusbooneysii';

  @override
  String get commonAll => 'Dhammaan';

  @override
  String get commonNotes => 'Qoraallo';

  @override
  String get commonDescription => 'Sharaxaad';

  @override
  String get commonStatus => 'Xaaladda';

  @override
  String get commonDate => 'Taariikhda';

  @override
  String get commonTotal => 'Wadarta';

  @override
  String get commonDetails => 'Faahfaahin';

  @override
  String get validationRequired => 'Goobtan waa lama huraan';

  @override
  String get validationPhone => 'Geli lambar telefoon oo sax ah';

  @override
  String get validationInvalidNumber => 'Geli lambar sax ah';

  @override
  String validationMinLength(int count) {
    return 'Ugu yaraan $count xaraf ayaa loo baahan yahay';
  }

  @override
  String get validationPasswordMismatch => 'Furayaasha sirta ah isma laha';

  @override
  String get setupWizardTitle => 'Dejinta Hore';

  @override
  String get setupWizardSubtitle =>
      'Habee macluumaadka ganacsiga iyo koontada maamulaha';

  @override
  String get setupBusinessName => 'Magaca Ganacsiga';

  @override
  String get setupCurrency => 'Lacagta';

  @override
  String get setupPhoneNumber => 'Telefoonka Ganacsiga';

  @override
  String get setupAddressOptional => 'Cinwaanka Ganacsiga (Ikhtiyaari)';

  @override
  String get setupStorageTitle => 'Goobta xogta app-ka';

  @override
  String get setupStorageDefault =>
      'Waxa la isticmaalayaa galka xogta caadiga ah';

  @override
  String get setupStorageChoose => 'Dooro gal';

  @override
  String get setupStorageFolderInfo =>
      'Galka Wefcho-MS ayaa laga dhex abuuri doonaa meesha aad doorato.';

  @override
  String get setupStorageAndroidInfo =>
      'Android xogta shaqaynaysa waxay ku kaydisaa gal app oo ammaan ah. Isticmaal Backup & Restore si aad nuqul ugu kaydiso meesha aad doorato.';

  @override
  String get cleanupTitle => 'Nadiifinta taariikhda';

  @override
  String get cleanupSubtitle =>
      'Tirtir diiwaannada hore si boos looga helo kaydka gudaha.';

  @override
  String get cleanupRetention => 'Hay taariikhda dhow';

  @override
  String get cleanupOneMonth => 'Ka weyn 1 bil';

  @override
  String get cleanupThreeMonths => 'Ka weyn 3 bilood';

  @override
  String get cleanupCustomDate => 'Dooro taariikh go\'an';

  @override
  String get cleanupChooseDate => 'Tirtir diiwaannada ka hor';

  @override
  String get cleanupBenefits => 'Faa\'iidooyinka';

  @override
  String get cleanupBenefitsBody =>
      'Waxay yarayn kartaa cabbirka xogta waxayna gaabin kartaa liisaska taariikhda.';

  @override
  String get cleanupRisks => 'Khataraha';

  @override
  String get cleanupRisksBody =>
      'Tirtiristu waa joogto. Nadiifinta iibku waxay sidoo kale tirtiraysaa deymo iyo lacag-bixinno ku xiran, oo ay ku jiraan hadhaaga aan la bixin. Nadiifinta lacag-bixintu waxay dib u xisaabinaysaa hadhaaga iibka iyo deynta. Marka hore dhoofi ama kaydi diiwaannada aad u baahan karto.';

  @override
  String get cleanupReview => 'Dib u eeg diiwaannada la tirtirayo';

  @override
  String get cleanupConfirmTitle => 'Xaqiiji tirtirid joogto ah';

  @override
  String get cleanupAcknowledge =>
      'Waan fahmay in diiwaannadan aan app-ka dib looga soo celin karin.';

  @override
  String get cleanupDelete => 'Tirtir taariikhda la doortay';

  @override
  String get cleanupNoneSelected => 'Dooro ugu yaraan hal nooc oo taariikh ah.';

  @override
  String get cleanupNoRecords =>
      'Wax diiwaan ah lagama helin ka hor taariikhdan.';

  @override
  String get cleanupDone =>
      'Taariikhda la doortay waa la tirtiray, xogtana waa la isku ururiyey.';

  @override
  String get cleanupSalesDetails =>
      'Iibka (deynta iyo lacag-bixinnada ku xiran way la tirmayaan)';

  @override
  String get cleanupAuditLogs => 'Diiwaannada audit-ka';

  @override
  String get setupAdminFullName => 'Magaca Buuxa ee Maamulaha';

  @override
  String get setupConfirmPassword => 'Xaqiiji Furaha Sirta';

  @override
  String get setupCompleteButton => 'Dhammaystir Dejinta';

  @override
  String get authUsername => 'Magaca Isticmaalaha';

  @override
  String get authPassword => 'Furaha Sirta';

  @override
  String get authSignInTitle => 'Soo gal si aad u sii wadato';

  @override
  String get authSignInButton => 'Soo Gal';

  @override
  String get authRememberMe => 'I xasuusnow markaan soo galo';

  @override
  String get authInvalidCredentials =>
      'Magaca isticmaalaha ama furaha sirta waa khalad';

  @override
  String get authAccountDisabled => 'Koontadan waa la xiray';

  @override
  String get authLogout => 'Ka Bax';

  @override
  String get authChangePassword => 'Beddel Furaha Sirta';

  @override
  String get authCurrentPassword => 'Furaha Sirta Hadda';

  @override
  String get authNewPassword => 'Furaha Sirta Cusub';

  @override
  String get usersTabStaff => 'Shaqaalaha';

  @override
  String get usersTabRoles => 'Doorarka iyo Ogolaanshaha';

  @override
  String get usersTabAuditLogs => 'Diiwaanka Baaritaanka';

  @override
  String get usersAddUser => 'Ku Dar Shaqaale';

  @override
  String get usersEditUser => 'Wax Ka Beddel Isticmaale';

  @override
  String get usersFullName => 'Magaca Buuxa';

  @override
  String get usersRole => 'Doorka';

  @override
  String get usersStatus => 'Xaaladda';

  @override
  String get usersActive => 'Firfircoon';

  @override
  String get usersInactive => 'Xiran';

  @override
  String get usersResetPassword => 'Dib U Deji Furaha Sirta';

  @override
  String get auditTime => 'Waqtiga';

  @override
  String get auditAction => 'Ficilka';

  @override
  String get auditDetails => 'Faahfaahin';

  @override
  String get dashRefresh => 'Cusbooneysii Sabuuradda';

  @override
  String get dashRegisteredProducts => 'Alaabta Diiwaangashan';

  @override
  String get dashTotalStockQty => 'Tirada Kaydka Guud';

  @override
  String get dashLowStock => 'Kayd Yar';

  @override
  String get dashOutOfStock => 'Kayd Dhamaaday';

  @override
  String get dashSalesToday => 'Iibka Maanta';

  @override
  String get dashSalesMonth => 'Iibka Bishan';

  @override
  String get dashTotalRevenue => 'Dakhliga Guud';

  @override
  String get dashOutstandingCredit => 'Deynta Maqan';

  @override
  String get dashPaymentsCollected => 'Lacagta La Ururiyay';

  @override
  String get dashDailySalesChart => 'Iibka Maalinlaha ah';

  @override
  String get dashTopProductsChart => 'Alaabta Ugu Iibka Badan';

  @override
  String get dashRecentSales => 'Iibkii Ugu Dambeeyay';

  @override
  String get dashRecentMovements => 'Dhaqdhaqaaqa Kaydka';

  @override
  String get dashUpcomingDeadlines => 'Waqtiga Deyn Bixinta';

  @override
  String get dashNoSalesYet => 'Weli xog iib ma jirto';

  @override
  String get dashNoProductSales => 'Weli iib alaab ma jiro';

  @override
  String get dashNoRecentSales => 'Ma jiro iib dhowaan dhacay';

  @override
  String get dashNoMovements => 'Ma jiro dhaqdhaqaaq kayd';

  @override
  String get dashNoDeadlines => 'Ma jiro waqti deyn bixin ah';

  @override
  String get prodName => 'Magaca Alaabta';

  @override
  String get prodSku => 'Koodhka (SKU)';

  @override
  String get prodBarcode => 'Baarkoodh (Ikhtiyaari)';

  @override
  String get prodUnit => 'Halbeegga';

  @override
  String get prodPurchasePrice => 'Qiimaha Iibsiga';

  @override
  String get prodSellingPrice => 'Qiimaha Iibinta';

  @override
  String get prodMinStock => 'Heerka Kaydka Ugu Yar';

  @override
  String get prodInitialQty => 'Tirada Bilowga';

  @override
  String get prodStock => 'Kaydka';

  @override
  String get prodSelectImage => 'Dooro Sawir';

  @override
  String get prodRemoveImage => 'Ka Saar';

  @override
  String get prodShowArchived => 'Muuji Kuwa La Kaydiyay';

  @override
  String get prodArchived => 'La Kaydiyay';

  @override
  String get prodUncategorized => 'Qayb La\'aan';

  @override
  String get prodAllCategories => 'Dhammaan Qaybaha';

  @override
  String get prodNoProducts => 'Alaab lama helin';

  @override
  String get prodNoCategories => 'Qayb lama helin';

  @override
  String get prodArchiveTitle => 'Kaydi Alaabta';

  @override
  String get prodDeleteTitle => 'Tirtir Alaabta';

  @override
  String get whActiveProducts => 'Alaabta Firfircoon';

  @override
  String get whTotalUnits => 'Wadarta Unugyada';

  @override
  String get whCostValuation => 'Qiimeynta Kharashka';

  @override
  String get whRetailValuation => 'Qiimeynta Iibka';

  @override
  String get whLowStockAlerts => 'Ogeysiiska Kaydka Yar';

  @override
  String get whOutOfStock => 'Kayd Dhamaaday';

  @override
  String get whStockAlerts => 'Ogeysiisyada Kaydka';

  @override
  String get whStockLevels => 'Heerarka Kaydka Bakhaarka';

  @override
  String get whStockIn => 'Ku Dar Kayd';

  @override
  String get whStockOut => 'Ka Saar Kayd';

  @override
  String get whReconciliation => 'Tirinta Kaydka / Dib U Heshiisiinta';

  @override
  String get whMovementType => 'Nooca Dhaqdhaqaaqa';

  @override
  String get whQuantity => 'Tirada';

  @override
  String get whCountedQty => 'Tirada Cusub ee La Tiriyay';

  @override
  String get whReason => 'Sababta / Qoraalka';

  @override
  String get whIn => 'Gal';

  @override
  String get whOut => 'Bax';

  @override
  String get whCount => 'Tiri';

  @override
  String get salesNewSale => 'Iib Cusub';

  @override
  String get salesHistory => 'Taariikhda Iibka';

  @override
  String get salesCurrentSale => 'Iibka Hadda';

  @override
  String get salesSelectProducts => 'Dooro alaabta lagu darayo';

  @override
  String get salesWalkInCustomer => 'Macmiil Caadi ah';

  @override
  String get salesCustomerRequiredCredit =>
      'Macmiil (Deynta waa lagama maarmaan)';

  @override
  String get salesDiscount => 'Dhimis';

  @override
  String get salesPaidAmount => 'Lacagta La Bixiyay';

  @override
  String get salesPaymentMethod => 'Habka Lacag Bixinta';

  @override
  String get salesCash => 'Kaash';

  @override
  String get salesBankTransfer => 'Xawaalad Bangi';

  @override
  String get salesOther => 'Kale';

  @override
  String get salesCreditReason => 'Sababta Deynta';

  @override
  String get salesCompleteSale => 'Dhammaystir Iibka';

  @override
  String get salesNoSales => 'Iib lama diiwaangelin';

  @override
  String get salesReceiptNumber => 'Rasiidka #';

  @override
  String get custRegister => 'Diiwaangeli Macmiil';

  @override
  String get custEdit => 'Wax Ka Beddel Macmiil';

  @override
  String get custPhone => 'Lambarka Telefoonka';

  @override
  String get custAddress => 'Cinwaanka (Ikhtiyaari)';

  @override
  String get custOutstanding => 'Haraaga';

  @override
  String get custViewProfile => 'Eeg Macluumaadka';

  @override
  String get custNoCustomers => 'Macmiil lama diiwaangelin';

  @override
  String get custPrintStatement => 'Daabac Bayaanka';

  @override
  String get custPurchasesTab => 'Iibsiga';

  @override
  String get custCreditsTab => 'Deymaha';

  @override
  String get custPaymentsTab => 'Lacag Bixinta';

  @override
  String get creditStatus => 'Xaaladda Deynta';

  @override
  String get creditUnpaid => 'Aan La Bixin';

  @override
  String get creditPartiallyPaid => 'Qayb La Bixiyay';

  @override
  String get creditOverdue => 'Waqti Dhaaf';

  @override
  String get creditPaid => 'La Bixiyay';

  @override
  String get creditDueDate => 'Taariikhda Bixinta';

  @override
  String get creditRecordPayment => 'Diiwaangeli Lacag Bixin';

  @override
  String get creditNoCredits => 'Deyn lama helin';

  @override
  String get payRecordedBy => 'Diiwaangeliyay';

  @override
  String get payReceipt => 'Rasiidka';

  @override
  String get payNoPayments => 'Lacag bixin lama diiwaangelin';

  @override
  String get repType => 'Nooca Warbixinta';

  @override
  String get repSalesSummary => 'Soo Koobidda Iibka';

  @override
  String get repSalesByProduct => 'Iibka Alaabta';

  @override
  String get repInventoryValuation => 'Kaydka iyo Qiimeynta';

  @override
  String get repCustomerCredits => 'Deynta Macaamiisha';

  @override
  String get repExportPdf => 'Dhoofi PDF';

  @override
  String get repExportExcel => 'Dhoofi Excel';

  @override
  String get repExportCsv => 'Dhoofi CSV';

  @override
  String get repNoRecords => 'Xog looma hayo muddada la doortay';

  @override
  String get notifCheckReminders => 'Hubi Xasuusinta';

  @override
  String get notifMarkAllRead => 'Dhammaan Ka Dhig Kuwa La Akhriyay';

  @override
  String get notifCopyMessage => 'Koobiyee Fariinta Xasuusinta';

  @override
  String get notifCopied => 'Fariinta xasuusinta waa la koobiyeeyay';

  @override
  String get notifMarkRead => 'Ka Dhig La Akhriyay';

  @override
  String get notifEmpty => 'Ogeysiisyo ma jiraan';

  @override
  String get setBusinessConfig => 'Dejinta Ganacsiga iyo Bakhaarka';

  @override
  String get setReminderDays => 'Maalmaha Xasuusinta Kahor';

  @override
  String get setAllowNegativeStock => 'U Oggolow Kayd Taban Iibka';

  @override
  String get setAutoBackup => 'Daar Kaydinta Tooska ah';

  @override
  String get setSaved => 'Dejinta waa la kaydiyay';

  @override
  String get setBackupTitle => 'Kaydinta iyo Soo Celinta Xogta';

  @override
  String get setNoBackupYet => 'Weli kayd lama samayn';

  @override
  String get setCreateBackup => 'Samee Kayd';

  @override
  String get setExportBackup => 'U Dhoofi Kaydka Galka';

  @override
  String get setRestoreBackup => 'Ka Soo Celi Kaydka';
}
