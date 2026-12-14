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
  String get navHome => 'হোম';

  @override
  String get navProducts => 'আমার জিনিস';

  @override
  String get navReminders => 'রিমাইন্ডার';

  @override
  String get navSettings => 'সেটিংস';

  @override
  String get homeTitle => 'হোম';

  @override
  String get homeEmptyTitle => 'এখনো কিছু সেভ করা হয়নি';

  @override
  String get homeEmptyBody =>
      'কেনা জিনিস অ্যাড করুন। রিসিপ্টের ছবি রাখুন, ওয়ারেন্টি শেষ হওয়ার আগে রিমাইন্ডার পাবেন।';

  @override
  String get homeSummaryTotal => 'সবগুলো';

  @override
  String get homeSummaryActive => 'এখনো আছে';

  @override
  String get homeSummaryExpiring => 'শীঘ্রই শেষ';

  @override
  String get homeSummaryExpired => 'শেষ হয়ে গেছে';

  @override
  String get homeSummaryArchived => 'আর্কাইভ';

  @override
  String get homeUpcomingTitle => 'শীঘ্রই শেষ হবে';

  @override
  String get homeUpcomingEmpty => 'কাছাকাছি কোনো ওয়ারেন্টি শেষ হচ্ছে না।';

  @override
  String get productsTitle => 'আমার জিনিস';

  @override
  String get productsEmptyTitle => 'এখনো খালি';

  @override
  String get productsEmptyBody => 'আপনার কেনা জিনিস এখানে দেখা যাবে।';

  @override
  String get productsNoResults =>
      'কিছু পাওয়া যায়নি। অন্য কিছু সার্চ করুন বা ফিল্টার ক্লিয়ার করুন।';

  @override
  String get productsSearchHint => 'নাম, ব্র্যান্ড, দোকান…';

  @override
  String get productsFilterCategory => 'ক্যাটাগরি';

  @override
  String get productsFilterStatus => 'স্ট্যাটাস';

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
  String get remindersTitle => 'রিমাইন্ডার';

  @override
  String get remindersEmpty =>
      'এখনো কোনো আপকামিং রিমাইন্ডার নেই। কোনো আইটেমে রিমাইন্ডার চালু করলে এখানে দেখা যাবে।';

  @override
  String get remindersPermissionTitle => 'ওয়ারেন্টি শেষ হওয়ার আগে মনে করাবে';

  @override
  String get remindersPermissionBody =>
      'কভারেজ শেষ হওয়ার আগে ফোনে রিমাইন্ডার পাঠাবো, যাতে রিসিপ্ট খুঁজে নিতে বা দোকানে কথা বলতে সময় পান। সব ফোনে এক্স্যাক্ট টাইমে নাও আসতে পারে—ব্যাটারি সেভার ডিলে করতে পারে।';

  @override
  String get remindersPermissionAllow => 'রিমাইন্ডার অ্যালাউ করুন';

  @override
  String get remindersPermissionDenied =>
      'এই অ্যাপের রিমাইন্ডার বন্ধ আছে। ফোন সেটিংস থেকে নোটিফিকেশন চালু করতে পারেন। আইটেম আর শেষ তারিখ অ্যাপে দেখা যাবে।';

  @override
  String get remindersReliabilityNote =>
      'ফোন অনুযায়ী রিমাইন্ডার একটু আগে/পরেও আসতে পারে।';

  @override
  String get remindersUpcomingTitle => 'আসছে';

  @override
  String remindersDaysBefore(int days) {
    return '$days দিন আগে';
  }

  @override
  String get remindersFilterAll => 'সব';

  @override
  String get remindersFilterSoon => '৭ দিনে';

  @override
  String get remindersFilterMonth => '৩০ দিনে';

  @override
  String get remindersFilterLater => 'পরে';

  @override
  String get remindersSectionThisWeek => 'এই সপ্তাহে';

  @override
  String get remindersSectionThisMonth => 'এই মাসে পরে';

  @override
  String get remindersSectionFurther => 'আরও পরে';

  @override
  String get remindersFilterEmpty => 'এই ফিল্টারে কিছু নেই। সব দেখুন।';

  @override
  String get remindersFireAtLabel => 'রিমাইন্ডার সময়';

  @override
  String remindersOffsetBadge(int days) {
    return 'শেষের $days দিন আগে';
  }

  @override
  String get archiveTitle => 'আর্কাইভ';

  @override
  String get archiveEmpty => 'আর্কাইভে কিছু নেই। ডিলিট করা আইটেম এখানে আসে।';

  @override
  String get archiveRestoreAction => 'ফিরে আনুন';

  @override
  String get archiveDeleteForeverAction => 'চিরতরে ডিলিট';

  @override
  String get archiveDeleteForeverTitle => 'চিরতরে ডিলিট করবেন?';

  @override
  String get archiveDeleteForeverBody =>
      'আইটেম আর এর ছবি এই ফোন থেকে মুছে যাবে। আর ফেরানো যাবে না।';

  @override
  String get archiveRestored => 'আমার জিনিসে ফিরে এসেছে';

  @override
  String get archiveDeletedForever => 'চিরতরে ডিলিট হয়েছে';

  @override
  String get settingsArchive => 'আর্কাইভ';

  @override
  String get settingsArchiveSubtitle => 'ফিরে আনুন বা চিরতরে ডিলিট করুন';

  @override
  String get settingsSectionBackup => 'ব্যাকআপ';

  @override
  String get settingsBackupExport => 'ব্যাকআপ এক্সপোর্ট';

  @override
  String get settingsBackupExportSubtitle => 'আইটেম ও ছবির কপি সেভ করুন';

  @override
  String get settingsBackupImport => 'ব্যাকআপ রিস্টোর';

  @override
  String get settingsBackupImportSubtitle =>
      'ব্যাকআপ ফাইল থেকে মার্জ বা রিপ্লেস';

  @override
  String get backupExportConfirmTitle => 'ব্যাকআপ এক্সপোর্ট করবেন?';

  @override
  String get backupExportConfirmBody =>
      'ফাইলে কেনার তথ্য, দোকানের যোগাযোগ ও রিসিপ্টের ছবি থাকতে পারে। বিশ্বস্ত লোক ছাড়া শেয়ার করবেন না। অটো আপলোড হয় না।';

  @override
  String get backupExportAction => 'এক্সপোর্ট';

  @override
  String get backupExportSuccess => 'ব্যাকআপ শেয়ার/সেভ করার জন্য রেডি';

  @override
  String get backupImportConfirmTitle => 'ব্যাকআপ রিস্টোর করবেন?';

  @override
  String get backupImportConfirmBody =>
      'মার্জ রাখবে আপনার ডেটা আর ফাইল থেকে যোগ/আপডেট করবে। রিপ্লেস আগে সব মুছে ফাইল বসাবে।';

  @override
  String get backupImportMerge => 'মার্জ';

  @override
  String get backupImportReplace => 'সব রিপ্লেস';

  @override
  String backupImportSuccess(int count) {
    return '$countটা আইটেম রিস্টোর হয়েছে';
  }

  @override
  String get backupImportUnsupported => 'এই ব্যাকআপ ফাইল সাপোর্ট করে না।';

  @override
  String get backupImportCorrupt => 'ব্যাকআপ ফাইল নষ্ট বা অসম্পূর্ণ লাগছে।';

  @override
  String get shareProductAction => 'শেয়ার';

  @override
  String get shareProductFooter => 'Warranty Keeper থেকে শেয়ার করা';

  @override
  String get notificationTitle => 'ওয়ারেন্টি শীঘ্রই শেষ';

  @override
  String notificationBodyToday(String productName) {
    return 'আপনার $productName-এর ওয়ারেন্টি আজ শেষ।';
  }

  @override
  String notificationBodyOneDay(String productName) {
    return 'আপনার $productName-এর ওয়ারেন্টি ১ দিনে শেষ।';
  }

  @override
  String notificationBodyDays(String productName, int days) {
    return 'আপনার $productName-এর ওয়ারেন্টি $days দিনে শেষ।';
  }

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get settingsSectionAppearance => 'দেখার ধরন ও ভাষা';

  @override
  String get settingsSectionPreferences => 'ডিফল্ট';

  @override
  String get settingsSectionAbout => 'অ্যাবাউট';

  @override
  String get settingsSectionPro => 'প্রো';

  @override
  String get settingsProTitle => 'Warranty Keeper Pro';

  @override
  String get settingsProStatusFree => 'ফ্রি প্ল্যান';

  @override
  String get settingsProStatusPro => 'প্রো চালু আছে';

  @override
  String get settingsProBuy => 'প্রো নিন';

  @override
  String get settingsProRestore => 'পারচেজ রিস্টোর করুন';

  @override
  String get settingsProPriceUnknown =>
      'দাম Google Play-তে দেখাবে, যখন অ্যাভেইলেবল থাকবে';

  @override
  String get settingsCurrency => 'ডিফল্ট কারেন্সি';

  @override
  String get settingsExpiringSoon => 'এন্ডিং সুন দেখাবে';

  @override
  String settingsExpiringSoonOption(int days) {
    return '$days দিনের মধ্যে';
  }

  @override
  String get settingsReminderTime => 'রিমাইন্ডারের সময়';

  @override
  String get settingsReminderOffsets => 'ডিফল্ট রিমাইন্ডার দিন';

  @override
  String get settingsReminderOffsetsHelp =>
      'নতুন আইটেমে এগুলো ব্যবহার হবে। পরে প্রতিটি আইটেমে বদলাতে পারবেন।';

  @override
  String settingsReminderOffsetDays(int days) {
    return '$days দিন আগে';
  }

  @override
  String get settingsPrivacy => 'প্রাইভেসি';

  @override
  String get settingsAbout => 'Warranty Keeper সম্পর্কে';

  @override
  String get settingsSupport => 'সাপোর্ট';

  @override
  String get settingsSupportEmailCopied => 'সাপোর্ট ইমেইল কপি হয়েছে';

  @override
  String get privacyTitle => 'প্রাইভেসি';

  @override
  String get privacyBody =>
      'Warranty Keeper আপনার কেনার তথ্য, নোট আর রিসিপ্টের ছবি শুধু এই ফোনে রাখে। এই ভার্সনে কোনো অ্যাকাউন্ট বা ক্লাউড সিঙ্ক নেই।\n\nক্যামেরা পারমিশন শুধু ছবি তোলার সময় চাই, আর নোটিফিকেশন শুধু যাতে আপনি যে ওয়ারেন্টি এন্ড ডেট সেভ করেছেন তার আগে মনে করিয়ে দিতে পারি।\n\nফ্রি প্ল্যানে কিছু লিস্ট স্ক্রিনে Google Mobile Ads-এর ব্যানার দেখা যেতে পারে। অপশনাল প্রো Google Play Billing ব্যবহার করে। Google-এর এই সার্ভিস নিজের পলিসি অনুযায়ী ডেটা নিতে পারে।\n\nযেকোনো সময় আইটেম ডিলিট করলে তার তথ্য আর ছবি এই অ্যাপ থেকে মুছে যাবে।';

  @override
  String get proUpgradeTitle => 'ফ্রি প্ল্যানের লিমিট';

  @override
  String proLimitProducts(int limit) {
    return 'ফ্রি প্ল্যানে সর্বোচ্চ $limitটা আইটেম সেভ করা যায়। আনলিমিটেড আইটেম আর ব্যানার ছাড়া থাকতে প্রো নিন।';
  }

  @override
  String proLimitAttachments(int limit) {
    return 'ফ্রি প্ল্যানে প্রতি আইটেমে সর্বোচ্চ $limitটা ছবি। আরও ছবির জন্য প্রো নিন।';
  }

  @override
  String get proGoToSettings => 'প্রো সেটিংস খুলুন';

  @override
  String get proBillingUnavailable =>
      'এই ডিভাইসে এখন বিলিং পাওয়া যাচ্ছে না। অফলাইনে আপনার আইটেম ঠিকই কাজ করবে।';

  @override
  String get proProductUnavailable =>
      'Google Play-তে প্রো এখনো সেট আপ নেই। পরে রিস্টোর ট্রাই করুন, বা ফ্রি প্ল্যান ব্যবহার করুন।';

  @override
  String get proPurchaseFailed => 'পারচেজ শেষ হয়নি। আবার ট্রাই করুন।';

  @override
  String get proRestoreSuccess => 'প্রো পারচেজ রিস্টোর হয়েছে।';

  @override
  String get proRestoreNone =>
      'এই Google অ্যাকাউন্টে কোনো প্রো পারচেজ পাওয়া যায়নি।';

  @override
  String get aboutTitle => 'অ্যাবাউট';

  @override
  String aboutBody(String publisher) {
    return 'Warranty Keeper দিয়ে কেনা জিনিস ট্র্যাক রাখুন, রিসিপ্টের ছবি সেভ করুন, আর কভারেজ শেষ হওয়ার আগে ফোনে রিমাইন্ডার পাবেন।\n\nএটা ওয়ারেন্টি প্রোভাইডার, ম্যানুফ্যাকচারার পোর্টাল বা ইনসিওরেন্স নয়। শেষ তারিখ আপনি যা লিখেন সেটা থেকে—ব্র্যান্ডের নিয়ম আমরা চেক করি না।\n\nপাবলিশার: $publisher';
  }

  @override
  String get addProductAction => 'জিনিস অ্যাড করুন';

  @override
  String get editProductAction => 'এডিট করুন';

  @override
  String get saveAction => 'সেভ';

  @override
  String get cancelAction => 'ক্যানসেল';

  @override
  String get deleteAction => 'ডিলিট';

  @override
  String get retryAction => 'আবার চেষ্টা';

  @override
  String get closeAction => 'বন্ধ';

  @override
  String get loadingLabel => 'লোড হচ্ছে…';

  @override
  String get errorGeneric => 'কিছু একটা সমস্যা হয়েছে। আবার ট্রাই করুন।';

  @override
  String get deleteProductTitle => 'আর্কাইভে রাখবেন?';

  @override
  String get deleteProductBody =>
      'জিনিস আমার জিনিস থেকে সরে আর্কাইভে যাবে। পরে ফিরে আনতে পারবেন, অথবা সেটিংস → আর্কাইভ থেকে চিরতরে ডিলিট করতে পারবেন।';

  @override
  String get archiveAction => 'আর্কাইভে রাখুন';

  @override
  String get unsavedChangesTitle => 'সেভ না করে বের হবেন?';

  @override
  String get unsavedChangesBody => 'আপনার কিছু পরিবর্তন এখনো সেভ হয়নি।';

  @override
  String get discardAction => 'বের হন';

  @override
  String get keepEditingAction => 'থাকুন';

  @override
  String get productSaved => 'সেভ হয়েছে';

  @override
  String get productDeleted => 'আর্কাইভে গেছে';

  @override
  String get sectionProductInfo => 'জিনিসের তথ্য';

  @override
  String get sectionPurchaseInfo => 'কেনার তথ্য';

  @override
  String get sectionWarranty => 'ওয়ারেন্টি';

  @override
  String get sectionReminders => 'রিমাইন্ডার';

  @override
  String get sectionNotes => 'নোট';

  @override
  String get sectionProductPhotos => 'প্রোডাক্টের ছবি';

  @override
  String get sectionAttachments => 'ছবি ও রিসিপ্ট';

  @override
  String get attachmentAddProductPhoto => 'প্রোডাক্টের ছবি যোগ';

  @override
  String attachmentProductPhotoLimit(int max) {
    return 'সর্বোচ্চ $maxটা প্রোডাক্ট ছবি রাখা যায়।';
  }

  @override
  String get productPhotosEmpty => 'এখনো কোনো প্রোডাক্ট ছবি নেই।';

  @override
  String get fieldName => 'জিনিসের নাম';

  @override
  String get fieldCategory => 'ক্যাটাগরি';

  @override
  String get fieldBrand => 'ব্র্যান্ড';

  @override
  String get fieldModel => 'মডেল';

  @override
  String get fieldSerialNumber => 'সিরিয়াল নম্বর';

  @override
  String get fieldPurchaseDate => 'কেনার তারিখ';

  @override
  String get fieldPurchasePrice => 'দাম';

  @override
  String get fieldCurrency => 'কারেন্সি';

  @override
  String get fieldSellerName => 'দোকান / সেলার';

  @override
  String get fieldSellerPhone => 'দোকানের ফোন';

  @override
  String get fieldSellerAddress => 'দোকানের ঠিকানা';

  @override
  String get fieldWarrantyMode => 'ওয়ারেন্টি কীভাবে রাখবেন';

  @override
  String get fieldDurationValue => 'কতদিন';

  @override
  String get fieldDurationUnit => 'ইউনিট';

  @override
  String get fieldManualExpiry => 'শেষ হওয়ার তারিখ';

  @override
  String get fieldWarrantyNotes => 'ওয়ারেন্টি নোট';

  @override
  String get fieldNotes => 'অন্যান্য নোট';

  @override
  String get fieldReminderEnabled => 'শেষ হওয়ার আগে মনে করাবে';

  @override
  String get fieldExpiryPreview => 'ওয়ারেন্টি শেষ হবে';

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
  String get warrantyModeNone => 'ওয়ারেন্টি নেই';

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
  String get statusNoWarranty => 'ওয়ারেন্টি নেই';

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
      'এই তারিখ আপনি যা লিখেছেন সেটা থেকে। ব্র্যান্ডের নিয়ম আমরা চেক করি না।';

  @override
  String get categoryMobilePhones => 'ফোন';

  @override
  String get categoryComputersLaptops => 'কম্পিউটার ও ল্যাপটপ';

  @override
  String get categoryTvsEntertainment => 'টিভি ও এন্টারটেইনমেন্ট';

  @override
  String get categoryHomeAppliances => 'ঘরের যন্ত্রপাতি';

  @override
  String get categoryKitchenAppliances => 'রান্নাঘর';

  @override
  String get categoryFurniture => 'ফার্নিচার';

  @override
  String get categoryVehiclesAccessories => 'গাড়ি ও অ্যাকসেসরিজ';

  @override
  String get categoryToolsEquipment => 'টুলস';

  @override
  String get categoryFashionAccessories => 'ফ্যাশন';

  @override
  String get categoryOther => 'অন্যান্য';

  @override
  String get settingsLanguage => 'ভাষা';

  @override
  String get settingsTheme => 'থিম';

  @override
  String get settingsAppVersion => 'অ্যাপ ভার্সন';

  @override
  String get settingsOptionSystem => 'সিস্টেম';

  @override
  String get settingsOptionLight => 'লাইট';

  @override
  String get settingsOptionDark => 'ডার্ক';

  @override
  String get settingsLanguageEnglish => 'ইংলিশ';

  @override
  String get settingsLanguageBangla => 'বাংলা';

  @override
  String get optionalLabel => 'অপশনাল';

  @override
  String get attachmentsEmpty => 'এখনো কোনো রিসিপ্ট/ওয়ারেন্টি ছবি নেই।';

  @override
  String get attachmentsAfterSave =>
      'সেভ করার পর আইটেম খুলে রিসিপ্টের ছবি অ্যাড করতে পারবেন।';

  @override
  String get attachmentAddReceipt => 'রিসিপ্ট ছবি অ্যাড করুন';

  @override
  String get attachmentAddWarrantyCard => 'ওয়ারেন্টি কার্ড অ্যাড করুন';

  @override
  String get attachmentTakePhoto => 'ছবি তুলুন';

  @override
  String get attachmentPickGallery => 'গ্যালারি থেকে নিন';

  @override
  String get attachmentRemove => 'ছবি বাদ দিন';

  @override
  String get attachmentPreviewTitle => 'ছবি';

  @override
  String get attachmentPermissionDenied =>
      'ছবির পারমিশন বন্ধ আছে। ফোন সেটিংস থেকে চালু করতে পারেন।';

  @override
  String get attachmentFailed => 'ছবি সেভ করা যায়নি। আবার ট্রাই করুন।';

  @override
  String get attachmentStorageFull => 'ফোনে জায়গা কম আছে।';

  @override
  String get attachmentKindReceipt => 'রিসিপ্ট';

  @override
  String get attachmentKindWarrantyCard => 'ওয়ারেন্টি কার্ড';

  @override
  String get attachmentKindProductPhoto => 'জিনিসের ছবি';

  @override
  String get attachmentKindOther => 'অন্য ছবি';

  @override
  String get openSystemSettings => 'সেটিংস খুলুন';
}
