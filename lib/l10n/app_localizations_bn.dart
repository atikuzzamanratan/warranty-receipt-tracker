// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'Warranty Keeper';

  @override
  String get navHome => 'Home';

  @override
  String get navProducts => 'আমার জিনিস';

  @override
  String get navReminders => 'Reminder';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeEmptyTitle => 'এখনো কিছু save করা হয়নি';

  @override
  String get homeEmptyBody =>
      'কেনা জিনিস add করুন। Receipt-এর ছবি রাখুন, warranty শেষ হওয়ার আগে reminder পাবেন।';

  @override
  String get homeSummaryTotal => 'সবগুলো';

  @override
  String get homeSummaryActive => 'এখনো আছে';

  @override
  String get homeSummaryExpiring => 'শীঘ্রই শেষ';

  @override
  String get homeSummaryExpired => 'শেষ হয়ে গেছে';

  @override
  String get homeUpcomingTitle => 'শীঘ্রই শেষ হবে';

  @override
  String get homeUpcomingEmpty => 'কাছাকাছি কোনো warranty শেষ হচ্ছে না।';

  @override
  String get productsTitle => 'আমার জিনিস';

  @override
  String get productsEmptyTitle => 'এখনো খালি';

  @override
  String get productsEmptyBody => 'আপনার কেনা জিনিস এখানে দেখা যাবে।';

  @override
  String get productsNoResults =>
      'কিছু পাওয়া যায়নি। অন্য কিছু search করুন বা filter clear করুন।';

  @override
  String get productsSearchHint => 'নাম, brand, দোকান…';

  @override
  String get productsFilterCategory => 'Category';

  @override
  String get productsFilterStatus => 'Status';

  @override
  String get productsFilterAll => 'সব';

  @override
  String get productsSortLabel => 'সাজান';

  @override
  String get productsSortUpdated => 'শেষ আপডেট';

  @override
  String get productsSortName => 'নাম';

  @override
  String get productsSortPurchaseDate => 'কেনার তারিখ';

  @override
  String get productsSortExpiry => 'শেষ হওয়ার তারিখ';

  @override
  String get remindersTitle => 'Reminder';

  @override
  String get remindersEmpty =>
      'এখনো কোনো upcoming reminder নেই। কোনো item-এ reminder চালু করলে এখানে দেখা যাবে।';

  @override
  String get remindersPermissionTitle => 'Warranty শেষ হওয়ার আগে মনে করাবে';

  @override
  String get remindersPermissionBody =>
      'Coverage শেষ হওয়ার আগে phone-এ reminder পাঠাবো, যাতে receipt খুঁজে নিতে বা দোকানে কথা বলতে সময় পান। সব phone-এ exact time-এ নাও আসতে পারে—battery saver delay করতে পারে।';

  @override
  String get remindersPermissionAllow => 'Reminder allow করুন';

  @override
  String get remindersPermissionDenied =>
      'এই app-এর reminder বন্ধ আছে। Phone Settings থেকে notification চালু করতে পারেন। Item আর শেষ তারিখ app-এ দেখা যাবে।';

  @override
  String get remindersReliabilityNote =>
      'Phone অনুযায়ী reminder একটু আগে/পরেও আসতে পারে।';

  @override
  String get remindersUpcomingTitle => 'আসছে';

  @override
  String remindersDaysBefore(int days) {
    return '$days দিন আগে';
  }

  @override
  String get notificationTitle => 'Warranty শীঘ্রই শেষ';

  @override
  String notificationBodyToday(String productName) {
    return 'আপনার $productName-এর warranty আজ শেষ।';
  }

  @override
  String notificationBodyOneDay(String productName) {
    return 'আপনার $productName-এর warranty ১ দিনে শেষ।';
  }

  @override
  String notificationBodyDays(String productName, int days) {
    return 'আপনার $productName-এর warranty $days দিনে শেষ।';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAppearance => 'দেখার ধরন ও ভাষা';

  @override
  String get settingsSectionPreferences => 'Default';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsCurrency => 'Default currency';

  @override
  String get settingsExpiringSoon => 'Ending soon দেখাবে';

  @override
  String settingsExpiringSoonOption(int days) {
    return '$days দিনের মধ্যে';
  }

  @override
  String get settingsReminderTime => 'Reminder-এর সময়';

  @override
  String get settingsReminderOffsets => 'Default reminder দিন';

  @override
  String get settingsReminderOffsetsHelp =>
      'নতুন item-এ এগুলো ব্যবহার হবে। পরে প্রতিটি item-এ বদলাতে পারবেন।';

  @override
  String settingsReminderOffsetDays(int days) {
    return '$days দিন আগে';
  }

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsAbout => 'Warranty Keeper সম্পর্কে';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsSupportEmailCopied => 'Support email copy হয়েছে';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyBody =>
      'Warranty Keeper আপনার কেনার তথ্য, note আর receipt-এর ছবি শুধু এই ফোনে রাখে। এই version-এ কোনো account বা cloud sync নেই।\n\nCamera permission শুধু ছবি তোলার সময় চাই, আর notification শুধু যাতে আপনি যে warranty end date save করেছেন তার আগে মনে করিয়ে দিতে পারি।\n\nপরে Ad বা in-app purchase আসতে পারে। তখন সেই service নিজের policy অনুযায়ী data নিতে পারে—এই পাতা আপডেট করা হবে।\n\nযেকোনো সময় item delete করলে তার তথ্য আর ছবি এই app থেকে মুছে যাবে।';

  @override
  String get aboutTitle => 'About';

  @override
  String aboutBody(String publisher) {
    return 'Warranty Keeper দিয়ে কেনা জিনিস track রাখুন, receipt-এর ছবি save করুন, আর coverage শেষ হওয়ার আগে phone-এ reminder পাবেন।\n\nএটা warranty provider, manufacturer portal বা insurance নয়। শেষ তারিখ আপনি যা লিখেন সেটা থেকে—brand-এর নিয়ম আমরা check করি না।\n\nPublisher: $publisher';
  }

  @override
  String get addProductAction => 'জিনিস add করুন';

  @override
  String get editProductAction => 'Edit করুন';

  @override
  String get saveAction => 'Save';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get deleteAction => 'Delete';

  @override
  String get retryAction => 'আবার চেষ্টা';

  @override
  String get closeAction => 'বন্ধ';

  @override
  String get loadingLabel => 'লোড হচ্ছে…';

  @override
  String get errorGeneric => 'কিছু একটা সমস্যা হয়েছে। আবার try করুন।';

  @override
  String get deleteProductTitle => 'এটা delete করবেন?';

  @override
  String get deleteProductBody => 'এই ফোন থেকে জিনিস আর এর ছবিগুলো মুছে যাবে।';

  @override
  String get unsavedChangesTitle => 'Save না করে বের হবেন?';

  @override
  String get unsavedChangesBody => 'আপনার কিছু পরিবর্তন এখনো save হয়নি।';

  @override
  String get discardAction => 'বের হন';

  @override
  String get keepEditingAction => 'থাকুন';

  @override
  String get productSaved => 'Save হয়েছে';

  @override
  String get productDeleted => 'Delete হয়েছে';

  @override
  String get sectionProductInfo => 'জিনিসের তথ্য';

  @override
  String get sectionPurchaseInfo => 'কেনার তথ্য';

  @override
  String get sectionWarranty => 'Warranty';

  @override
  String get sectionReminders => 'Reminder';

  @override
  String get sectionNotes => 'Note';

  @override
  String get sectionAttachments => 'ছবি ও receipt';

  @override
  String get fieldName => 'জিনিসের নাম';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldBrand => 'Brand';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldSerialNumber => 'Serial number';

  @override
  String get fieldPurchaseDate => 'কেনার তারিখ';

  @override
  String get fieldPurchasePrice => 'দাম';

  @override
  String get fieldCurrency => 'Currency';

  @override
  String get fieldSellerName => 'দোকান / seller';

  @override
  String get fieldSellerPhone => 'দোকানের ফোন';

  @override
  String get fieldSellerAddress => 'দোকানের ঠিকানা';

  @override
  String get fieldWarrantyMode => 'Warranty কীভাবে রাখবেন';

  @override
  String get fieldDurationValue => 'কতদিন';

  @override
  String get fieldDurationUnit => 'Unit';

  @override
  String get fieldManualExpiry => 'শেষ হওয়ার তারিখ';

  @override
  String get fieldWarrantyNotes => 'Warranty note';

  @override
  String get fieldNotes => 'অন্যান্য note';

  @override
  String get fieldReminderEnabled => 'শেষ হওয়ার আগে মনে করাবে';

  @override
  String get fieldExpiryPreview => 'Warranty শেষ হবে';

  @override
  String get requiredField => 'দরকার';

  @override
  String get validationNameBlank => 'জিনিসের নাম লিখুন।';

  @override
  String get validationPurchaseDateInvalid => 'ঠিক কেনার তারিখ দিন।';

  @override
  String get validationDurationInvalid => 'কত মাস বা বছর, সেটা লিখুন।';

  @override
  String get validationDurationUnitMissing => 'মাস না বছর, বেছে নিন।';

  @override
  String get validationManualExpiryInvalid => 'ঠিক শেষ হওয়ার তারিখ দিন।';

  @override
  String get warrantyModeDuration => 'কেনার তারিখ থেকে (মাস/বছর)';

  @override
  String get warrantyModeManual => 'শেষ তারিখ জানি';

  @override
  String get warrantyModeNone => 'Warranty নেই';

  @override
  String get warrantyModeUnknown => 'নিশ্চিত না';

  @override
  String get durationUnitMonths => 'মাস';

  @override
  String get durationUnitYears => 'বছর';

  @override
  String get statusActive => 'এখনো আছে';

  @override
  String get statusExpiringSoon => 'শীঘ্রই শেষ';

  @override
  String get statusExpired => 'শেষ';

  @override
  String get statusNoWarranty => 'Warranty নেই';

  @override
  String get statusUnknown => 'নিশ্চিত না';

  @override
  String daysRemaining(int days) {
    return '$days দিন বাকি';
  }

  @override
  String expiresOn(String date) {
    return 'শেষ $date';
  }

  @override
  String purchasedOn(String date) {
    return 'কিনেছি $date';
  }

  @override
  String get detailsTitle => 'বিস্তারিত';

  @override
  String get expiryExplanation =>
      'এই তারিখ আপনি যা লিখেছেন সেটা থেকে। Brand-এর নিয়ম আমরা check করি না।';

  @override
  String get categoryMobilePhones => 'ফোন';

  @override
  String get categoryComputersLaptops => 'Computer ও laptop';

  @override
  String get categoryTvsEntertainment => 'TV ও entertainment';

  @override
  String get categoryHomeAppliances => 'ঘরের যন্ত্রপাতি';

  @override
  String get categoryKitchenAppliances => 'রান্নাঘর';

  @override
  String get categoryFurniture => 'Furniture';

  @override
  String get categoryVehiclesAccessories => 'গাড়ি ও accessories';

  @override
  String get categoryToolsEquipment => 'টুলস';

  @override
  String get categoryFashionAccessories => 'Fashion';

  @override
  String get categoryOther => 'অন্যান্য';

  @override
  String get settingsLanguage => 'ভাষা';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsAppVersion => 'App version';

  @override
  String get settingsOptionSystem => 'System';

  @override
  String get settingsOptionLight => 'Light';

  @override
  String get settingsOptionDark => 'Dark';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageBangla => 'বাংলা';

  @override
  String get optionalLabel => 'optional';

  @override
  String get attachmentsEmpty =>
      'এখনো কোনো ছবি নেই। Receipt বা warranty card add করুন।';

  @override
  String get attachmentsAfterSave =>
      'Save করার পর item খুলে receipt-এর ছবি add করতে পারবেন।';

  @override
  String get attachmentAddReceipt => 'Receipt ছবি add করুন';

  @override
  String get attachmentAddWarrantyCard => 'Warranty card add করুন';

  @override
  String get attachmentTakePhoto => 'ছবি তুলুন';

  @override
  String get attachmentPickGallery => 'Gallery থেকে নিন';

  @override
  String get attachmentRemove => 'ছবি বাদ দিন';

  @override
  String get attachmentPreviewTitle => 'ছবি';

  @override
  String get attachmentPermissionDenied =>
      'ছবির permission বন্ধ আছে। Phone Settings থেকে চালু করতে পারেন।';

  @override
  String get attachmentFailed => 'ছবি save করা যায়নি। আবার try করুন।';

  @override
  String get attachmentStorageFull => 'ফোনে জায়গা কম আছে।';

  @override
  String get attachmentKindReceipt => 'Receipt';

  @override
  String get attachmentKindWarrantyCard => 'Warranty card';

  @override
  String get attachmentKindProductPhoto => 'জিনিসের ছবি';

  @override
  String get attachmentKindOther => 'অন্য ছবি';

  @override
  String get openSystemSettings => 'Settings খুলুন';
}
