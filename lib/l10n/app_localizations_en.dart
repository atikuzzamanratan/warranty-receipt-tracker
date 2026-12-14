// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Warranty Keeper';

  @override
  String get navHome => 'Home';

  @override
  String get navProducts => 'My stuff';

  @override
  String get navReminders => 'Reminders';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeEmptyTitle => 'Nothing saved yet';

  @override
  String get homeEmptyBody =>
      'Add something you bought. Keep the receipt photo and get a nudge before the warranty ends.';

  @override
  String get homeSummaryTotal => 'All items';

  @override
  String get homeSummaryActive => 'Still covered';

  @override
  String get homeSummaryExpiring => 'Ending soon';

  @override
  String get homeSummaryExpired => 'Already ended';

  @override
  String get homeUpcomingTitle => 'Coming up soon';

  @override
  String get homeUpcomingEmpty => 'No warranties ending soon.';

  @override
  String get productsTitle => 'My stuff';

  @override
  String get productsEmptyTitle => 'Nothing here yet';

  @override
  String get productsEmptyBody => 'Your bought items will show up here.';

  @override
  String get productsNoResults =>
      'No match. Try another search or clear filters.';

  @override
  String get productsSearchHint => 'Search name, brand, shop…';

  @override
  String get productsFilterCategory => 'Category';

  @override
  String get productsFilterStatus => 'Status';

  @override
  String get productsFilterAll => 'All';

  @override
  String get productsSortLabel => 'Sort';

  @override
  String get productsSortUpdated => 'Last updated';

  @override
  String get productsSortName => 'Name';

  @override
  String get productsSortPurchaseDate => 'Buy date';

  @override
  String get productsSortExpiry => 'End date';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersEmpty =>
      'No upcoming reminders. Turn reminders on for an item to see them here.';

  @override
  String get remindersPermissionTitle => 'Get a nudge before warranty ends';

  @override
  String get remindersPermissionBody =>
      'We’ll send a phone reminder before coverage ends, so you have time to find the receipt or call the shop. Delivery isn’t guaranteed on every phone—battery savers can delay it.';

  @override
  String get remindersPermissionAllow => 'Allow reminders';

  @override
  String get remindersPermissionDenied =>
      'Reminders are off for this app. You can turn notifications on in phone Settings. Your items and end dates still show in the app.';

  @override
  String get remindersReliabilityNote =>
      'Reminder time may shift a bit depending on your phone.';

  @override
  String get remindersUpcomingTitle => 'Coming up';

  @override
  String remindersDaysBefore(int days) {
    return '$days days before';
  }

  @override
  String get notificationTitle => 'Warranty ending soon';

  @override
  String notificationBodyToday(String productName) {
    return 'Your $productName warranty ends today.';
  }

  @override
  String notificationBodyOneDay(String productName) {
    return 'Your $productName warranty ends in 1 day.';
  }

  @override
  String notificationBodyDays(String productName, int days) {
    return 'Your $productName warranty ends in $days days.';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAppearance => 'Look & language';

  @override
  String get settingsSectionPreferences => 'Defaults';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsCurrency => 'Default currency';

  @override
  String get settingsExpiringSoon => 'Show as ending soon';

  @override
  String settingsExpiringSoonOption(int days) {
    return 'Within $days days';
  }

  @override
  String get settingsReminderTime => 'Reminder time';

  @override
  String get settingsReminderOffsets => 'Default reminder days';

  @override
  String get settingsReminderOffsetsHelp =>
      'Used for new items. You can change reminders on each item later.';

  @override
  String settingsReminderOffsetDays(int days) {
    return '$days days before';
  }

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsAbout => 'About Warranty Keeper';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsSupportEmailCopied => 'Support email copied';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyBody =>
      'Warranty Keeper keeps your purchase records, notes, and receipt photos on this phone only. There is no account and no cloud sync in this version.\n\nWe ask for camera access only when you take a photo, and notification access only so we can nudge you before a warranty end date you saved.\n\nAds or in-app purchase may be added later. If that happens, those services may collect data under their own policies, and this screen will be updated.\n\nYou can delete an item anytime to remove its details and photos from this app.';

  @override
  String get aboutTitle => 'About';

  @override
  String aboutBody(String publisher) {
    return 'Warranty Keeper helps you keep track of what you bought, save receipt photos, and get a local reminder before coverage ends.\n\nIt is not a warranty provider, manufacturer portal, or insurance service. End dates come from what you enter—we don’t check brand rules.\n\nPublisher: $publisher';
  }

  @override
  String get addProductAction => 'Add item';

  @override
  String get editProductAction => 'Edit item';

  @override
  String get saveAction => 'Save';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get deleteAction => 'Delete';

  @override
  String get retryAction => 'Try again';

  @override
  String get closeAction => 'Close';

  @override
  String get loadingLabel => 'Loading…';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get deleteProductTitle => 'Delete this item?';

  @override
  String get deleteProductBody =>
      'This removes the item and its photos from this phone.';

  @override
  String get unsavedChangesTitle => 'Leave without saving?';

  @override
  String get unsavedChangesBody => 'You have changes that aren’t saved yet.';

  @override
  String get discardAction => 'Leave';

  @override
  String get keepEditingAction => 'Keep editing';

  @override
  String get productSaved => 'Saved';

  @override
  String get productDeleted => 'Deleted';

  @override
  String get sectionProductInfo => 'About the item';

  @override
  String get sectionPurchaseInfo => 'Purchase';

  @override
  String get sectionWarranty => 'Warranty';

  @override
  String get sectionReminders => 'Reminders';

  @override
  String get sectionNotes => 'Notes';

  @override
  String get sectionAttachments => 'Photos & receipts';

  @override
  String get fieldName => 'Item name';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldBrand => 'Brand';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldSerialNumber => 'Serial number';

  @override
  String get fieldPurchaseDate => 'Buy date';

  @override
  String get fieldPurchasePrice => 'Price';

  @override
  String get fieldCurrency => 'Currency';

  @override
  String get fieldSellerName => 'Shop / seller';

  @override
  String get fieldSellerPhone => 'Shop phone';

  @override
  String get fieldSellerAddress => 'Shop address';

  @override
  String get fieldWarrantyMode => 'How to track warranty';

  @override
  String get fieldDurationValue => 'How long';

  @override
  String get fieldDurationUnit => 'Unit';

  @override
  String get fieldManualExpiry => 'End date';

  @override
  String get fieldWarrantyNotes => 'Warranty notes';

  @override
  String get fieldNotes => 'Extra notes';

  @override
  String get fieldReminderEnabled => 'Remind me before it ends';

  @override
  String get fieldExpiryPreview => 'Warranty ends on';

  @override
  String get requiredField => 'Needed';

  @override
  String get validationNameBlank => 'Please type an item name.';

  @override
  String get validationPurchaseDateInvalid => 'Please pick a valid buy date.';

  @override
  String get validationDurationInvalid =>
      'Please enter how many months or years.';

  @override
  String get validationDurationUnitMissing => 'Pick months or years.';

  @override
  String get validationManualExpiryInvalid => 'Please pick a valid end date.';

  @override
  String get warrantyModeDuration => 'From buy date (months/years)';

  @override
  String get warrantyModeManual => 'I know the end date';

  @override
  String get warrantyModeNone => 'No warranty';

  @override
  String get warrantyModeUnknown => 'Not sure';

  @override
  String get durationUnitMonths => 'Months';

  @override
  String get durationUnitYears => 'Years';

  @override
  String get statusActive => 'Still covered';

  @override
  String get statusExpiringSoon => 'Ending soon';

  @override
  String get statusExpired => 'Ended';

  @override
  String get statusNoWarranty => 'No warranty';

  @override
  String get statusUnknown => 'Not sure';

  @override
  String daysRemaining(int days) {
    return '$days days left';
  }

  @override
  String expiresOn(String date) {
    return 'Ends $date';
  }

  @override
  String purchasedOn(String date) {
    return 'Bought $date';
  }

  @override
  String get detailsTitle => 'Item details';

  @override
  String get expiryExplanation =>
      'This date comes from what you entered. We don’t check the brand’s rules.';

  @override
  String get categoryMobilePhones => 'Phones';

  @override
  String get categoryComputersLaptops => 'Computers & laptops';

  @override
  String get categoryTvsEntertainment => 'TV & entertainment';

  @override
  String get categoryHomeAppliances => 'Home appliances';

  @override
  String get categoryKitchenAppliances => 'Kitchen';

  @override
  String get categoryFurniture => 'Furniture';

  @override
  String get categoryVehiclesAccessories => 'Vehicles & accessories';

  @override
  String get categoryToolsEquipment => 'Tools';

  @override
  String get categoryFashionAccessories => 'Fashion';

  @override
  String get categoryOther => 'Other';

  @override
  String get settingsLanguage => 'Language';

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
  String get settingsLanguageBangla => 'Bangla';

  @override
  String get optionalLabel => 'optional';

  @override
  String get attachmentsEmpty =>
      'No photos yet. Add a receipt or warranty card.';

  @override
  String get attachmentsAfterSave =>
      'After you save, open the item to add receipt photos.';

  @override
  String get attachmentAddReceipt => 'Add receipt photo';

  @override
  String get attachmentAddWarrantyCard => 'Add warranty card';

  @override
  String get attachmentTakePhoto => 'Take photo';

  @override
  String get attachmentPickGallery => 'Choose from gallery';

  @override
  String get attachmentRemove => 'Remove photo';

  @override
  String get attachmentPreviewTitle => 'Photo';

  @override
  String get attachmentPermissionDenied =>
      'Photo access is off. You can turn it on in phone Settings.';

  @override
  String get attachmentFailed => 'Couldn’t save that photo. Please try again.';

  @override
  String get attachmentStorageFull => 'Not enough storage on this phone.';

  @override
  String get attachmentKindReceipt => 'Receipt';

  @override
  String get attachmentKindWarrantyCard => 'Warranty card';

  @override
  String get attachmentKindProductPhoto => 'Item photo';

  @override
  String get attachmentKindOther => 'Other photo';

  @override
  String get openSystemSettings => 'Open Settings';
}
