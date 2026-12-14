import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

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
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty Keeper'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'My stuff'**
  String get navProducts;

  /// No description provided for @navReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get navReminders;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add something you bought. Keep the receipt photo and get a nudge before the warranty ends.'**
  String get homeEmptyBody;

  /// No description provided for @homeSummaryTotal.
  ///
  /// In en, this message translates to:
  /// **'All items'**
  String get homeSummaryTotal;

  /// No description provided for @homeSummaryActive.
  ///
  /// In en, this message translates to:
  /// **'Still covered'**
  String get homeSummaryActive;

  /// No description provided for @homeSummaryExpiring.
  ///
  /// In en, this message translates to:
  /// **'Ending soon'**
  String get homeSummaryExpiring;

  /// No description provided for @homeSummaryExpired.
  ///
  /// In en, this message translates to:
  /// **'Already ended'**
  String get homeSummaryExpired;

  /// No description provided for @homeSummaryArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get homeSummaryArchived;

  /// No description provided for @homeUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming up soon'**
  String get homeUpcomingTitle;

  /// No description provided for @homeUpcomingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No warranties ending soon.'**
  String get homeUpcomingEmpty;

  /// No description provided for @productsTitle.
  ///
  /// In en, this message translates to:
  /// **'My stuff'**
  String get productsTitle;

  /// No description provided for @productsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get productsEmptyTitle;

  /// No description provided for @productsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your bought items will show up here.'**
  String get productsEmptyBody;

  /// No description provided for @productsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No match. Try another search or clear filters.'**
  String get productsNoResults;

  /// No description provided for @productsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, brand, shop…'**
  String get productsSearchHint;

  /// No description provided for @productsFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get productsFilterCategory;

  /// No description provided for @productsFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get productsFilterStatus;

  /// No description provided for @productsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get productsFilterAll;

  /// No description provided for @productsSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get productsSortLabel;

  /// No description provided for @productsSortUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get productsSortUpdated;

  /// No description provided for @productsSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get productsSortName;

  /// No description provided for @productsSortPurchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Buy date'**
  String get productsSortPurchaseDate;

  /// No description provided for @productsSortExpiry.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get productsSortExpiry;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No upcoming reminders. Turn reminders on for an item to see them here.'**
  String get remindersEmpty;

  /// No description provided for @remindersPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Get a nudge before warranty ends'**
  String get remindersPermissionTitle;

  /// No description provided for @remindersPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'We’ll send a phone reminder before coverage ends, so you have time to find the receipt or call the shop. Delivery isn’t guaranteed on every phone—battery savers can delay it.'**
  String get remindersPermissionBody;

  /// No description provided for @remindersPermissionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow reminders'**
  String get remindersPermissionAllow;

  /// No description provided for @remindersPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off for this app. You can turn notifications on in phone Settings. Your items and end dates still show in the app.'**
  String get remindersPermissionDenied;

  /// No description provided for @remindersReliabilityNote.
  ///
  /// In en, this message translates to:
  /// **'Reminder time may shift a bit depending on your phone.'**
  String get remindersReliabilityNote;

  /// No description provided for @remindersUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get remindersUpcomingTitle;

  /// No description provided for @remindersDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'{days} days before'**
  String remindersDaysBefore(int days);

  /// No description provided for @remindersFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get remindersFilterAll;

  /// No description provided for @remindersFilterSoon.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get remindersFilterSoon;

  /// No description provided for @remindersFilterMonth.
  ///
  /// In en, this message translates to:
  /// **'Next 30 days'**
  String get remindersFilterMonth;

  /// No description provided for @remindersFilterLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get remindersFilterLater;

  /// No description provided for @remindersSectionThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get remindersSectionThisWeek;

  /// No description provided for @remindersSectionThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Later this month'**
  String get remindersSectionThisMonth;

  /// No description provided for @remindersSectionFurther.
  ///
  /// In en, this message translates to:
  /// **'Further out'**
  String get remindersSectionFurther;

  /// No description provided for @remindersFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this filter. Try All.'**
  String get remindersFilterEmpty;

  /// No description provided for @remindersFireAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get remindersFireAtLabel;

  /// No description provided for @remindersOffsetBadge.
  ///
  /// In en, this message translates to:
  /// **'{days}d before end'**
  String remindersOffsetBadge(int days);

  /// No description provided for @archiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveTitle;

  /// No description provided for @archiveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No archived items. Deleted items show up here.'**
  String get archiveEmpty;

  /// No description provided for @archiveRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get archiveRestoreAction;

  /// No description provided for @archiveDeleteForeverAction.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get archiveDeleteForeverAction;

  /// No description provided for @archiveDeleteForeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete forever?'**
  String get archiveDeleteForeverTitle;

  /// No description provided for @archiveDeleteForeverBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes the item and its photos from this phone. You can’t undo this.'**
  String get archiveDeleteForeverBody;

  /// No description provided for @archiveRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored to My stuff'**
  String get archiveRestored;

  /// No description provided for @archiveDeletedForever.
  ///
  /// In en, this message translates to:
  /// **'Deleted forever'**
  String get archiveDeletedForever;

  /// No description provided for @settingsArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get settingsArchive;

  /// No description provided for @settingsArchiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore or permanently delete items'**
  String get settingsArchiveSubtitle;

  /// No description provided for @settingsSectionBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsSectionBackup;

  /// No description provided for @settingsBackupExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get settingsBackupExport;

  /// No description provided for @settingsBackupExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save a copy of your items and photos'**
  String get settingsBackupExportSubtitle;

  /// No description provided for @settingsBackupImport.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get settingsBackupImport;

  /// No description provided for @settingsBackupImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Merge or replace data from a backup file'**
  String get settingsBackupImportSubtitle;

  /// No description provided for @backupExportConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Export backup?'**
  String get backupExportConfirmTitle;

  /// No description provided for @backupExportConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The file may include purchase details, shop contacts, and receipt photos. Only share it with people you trust. Nothing is uploaded automatically.'**
  String get backupExportConfirmBody;

  /// No description provided for @backupExportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get backupExportAction;

  /// No description provided for @backupExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup ready to share or save'**
  String get backupExportSuccess;

  /// No description provided for @backupImportConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore backup?'**
  String get backupImportConfirmTitle;

  /// No description provided for @backupImportConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Choose how to apply the backup. Replace removes current items first. Merge keeps yours and adds or updates from the file.'**
  String get backupImportConfirmBody;

  /// No description provided for @backupImportMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get backupImportMerge;

  /// No description provided for @backupImportReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get backupImportReplace;

  /// No description provided for @backupImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restored {count} items'**
  String backupImportSuccess(int count);

  /// No description provided for @backupImportUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This backup file isn’t supported.'**
  String get backupImportUnsupported;

  /// No description provided for @backupImportCorrupt.
  ///
  /// In en, this message translates to:
  /// **'That backup file looks damaged or incomplete.'**
  String get backupImportCorrupt;

  /// No description provided for @shareProductAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareProductAction;

  /// No description provided for @shareProductFooter.
  ///
  /// In en, this message translates to:
  /// **'Shared from Warranty Keeper'**
  String get shareProductFooter;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty ending soon'**
  String get notificationTitle;

  /// No description provided for @notificationBodyToday.
  ///
  /// In en, this message translates to:
  /// **'Your {productName} warranty ends today.'**
  String notificationBodyToday(String productName);

  /// No description provided for @notificationBodyOneDay.
  ///
  /// In en, this message translates to:
  /// **'Your {productName} warranty ends in 1 day.'**
  String notificationBodyOneDay(String productName);

  /// No description provided for @notificationBodyDays.
  ///
  /// In en, this message translates to:
  /// **'Your {productName} warranty ends in {days} days.'**
  String notificationBodyDays(String productName, int days);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Look & language'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Defaults'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsSectionPro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get settingsSectionPro;

  /// No description provided for @settingsProTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty Keeper Pro'**
  String get settingsProTitle;

  /// No description provided for @settingsProStatusFree.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get settingsProStatusFree;

  /// No description provided for @settingsProStatusPro.
  ///
  /// In en, this message translates to:
  /// **'Pro is on'**
  String get settingsProStatusPro;

  /// No description provided for @settingsProBuy.
  ///
  /// In en, this message translates to:
  /// **'Get Pro'**
  String get settingsProBuy;

  /// No description provided for @settingsProRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get settingsProRestore;

  /// No description provided for @settingsProPriceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Price shown by Google Play when available'**
  String get settingsProPriceUnknown;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get settingsCurrency;

  /// No description provided for @settingsExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Show as ending soon'**
  String get settingsExpiringSoon;

  /// No description provided for @settingsExpiringSoonOption.
  ///
  /// In en, this message translates to:
  /// **'Within {days} days'**
  String settingsExpiringSoonOption(int days);

  /// No description provided for @settingsReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get settingsReminderTime;

  /// No description provided for @settingsReminderOffsets.
  ///
  /// In en, this message translates to:
  /// **'Default reminder days'**
  String get settingsReminderOffsets;

  /// No description provided for @settingsReminderOffsetsHelp.
  ///
  /// In en, this message translates to:
  /// **'Used for new items. You can change reminders on each item later.'**
  String get settingsReminderOffsetsHelp;

  /// No description provided for @settingsReminderOffsetDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days before'**
  String settingsReminderOffsetDays(int days);

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About Warranty Keeper'**
  String get settingsAbout;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupport;

  /// No description provided for @settingsSupportEmailCopied.
  ///
  /// In en, this message translates to:
  /// **'Support email copied'**
  String get settingsSupportEmailCopied;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'Warranty Keeper keeps your purchase records, notes, and receipt photos on this phone only. There is no account and no cloud sync in this version.\n\nWe ask for camera access only when you take a photo, and notification access only so we can nudge you before a warranty end date you saved.\n\nOn the free plan, Google Mobile Ads may show a banner on some list screens. Optional Pro uses Google Play Billing. Those Google services may collect data under their own policies.\n\nYou can delete an item anytime to remove its details and photos from this app.'**
  String get privacyBody;

  /// No description provided for @proUpgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Free plan limit'**
  String get proUpgradeTitle;

  /// No description provided for @proLimitProducts.
  ///
  /// In en, this message translates to:
  /// **'Free plan can save up to {limit} items. Get Pro for unlimited items and no banner ads.'**
  String proLimitProducts(int limit);

  /// No description provided for @proLimitAttachments.
  ///
  /// In en, this message translates to:
  /// **'Free plan allows up to {limit} photos per item. Get Pro for more.'**
  String proLimitAttachments(int limit);

  /// No description provided for @proGoToSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Pro settings'**
  String get proGoToSettings;

  /// No description provided for @proBillingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Billing isn’t available on this device right now. Your items still work offline.'**
  String get proBillingUnavailable;

  /// No description provided for @proProductUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Pro isn’t set up in Google Play yet. Try Restore later, or keep using the free plan.'**
  String get proProductUnavailable;

  /// No description provided for @proPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase didn’t finish. Please try again.'**
  String get proPurchaseFailed;

  /// No description provided for @proRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pro purchase restored.'**
  String get proRestoreSuccess;

  /// No description provided for @proRestoreNone.
  ///
  /// In en, this message translates to:
  /// **'No Pro purchase found for this Google account.'**
  String get proRestoreNone;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Warranty Keeper helps you keep track of what you bought, save receipt photos, and get a local reminder before coverage ends.\n\nIt is not a warranty provider, manufacturer portal, or insurance service. End dates come from what you enter—we don’t check brand rules.\n\nPublisher: {publisher}'**
  String aboutBody(String publisher);

  /// No description provided for @addProductAction.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addProductAction;

  /// No description provided for @editProductAction.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editProductAction;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryAction;

  /// No description provided for @closeAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingLabel;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @deleteProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to archive?'**
  String get deleteProductTitle;

  /// No description provided for @deleteProductBody.
  ///
  /// In en, this message translates to:
  /// **'The item leaves My stuff and goes to Archive. You can restore it later or delete it forever from Settings → Archive.'**
  String get deleteProductBody;

  /// No description provided for @archiveAction.
  ///
  /// In en, this message translates to:
  /// **'Move to archive'**
  String get archiveAction;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedChangesBody.
  ///
  /// In en, this message translates to:
  /// **'You have changes that aren’t saved yet.'**
  String get unsavedChangesBody;

  /// No description provided for @discardAction.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get discardAction;

  /// No description provided for @keepEditingAction.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditingAction;

  /// No description provided for @productSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get productSaved;

  /// No description provided for @productDeleted.
  ///
  /// In en, this message translates to:
  /// **'Moved to archive'**
  String get productDeleted;

  /// No description provided for @sectionProductInfo.
  ///
  /// In en, this message translates to:
  /// **'About the item'**
  String get sectionProductInfo;

  /// No description provided for @sectionPurchaseInfo.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get sectionPurchaseInfo;

  /// No description provided for @sectionWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get sectionWarranty;

  /// No description provided for @sectionReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get sectionReminders;

  /// No description provided for @sectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sectionNotes;

  /// No description provided for @sectionProductPhotos.
  ///
  /// In en, this message translates to:
  /// **'Product photos'**
  String get sectionProductPhotos;

  /// No description provided for @sectionAttachments.
  ///
  /// In en, this message translates to:
  /// **'Photos & receipts'**
  String get sectionAttachments;

  /// No description provided for @attachmentAddProductPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add product photo'**
  String get attachmentAddProductPhoto;

  /// No description provided for @attachmentProductPhotoLimit.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {max} product photos.'**
  String attachmentProductPhotoLimit(int max);

  /// No description provided for @productPhotosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No product photos yet.'**
  String get productPhotosEmpty;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get fieldName;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get fieldBrand;

  /// No description provided for @fieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get fieldModel;

  /// No description provided for @fieldSerialNumber.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get fieldSerialNumber;

  /// No description provided for @fieldPurchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Buy date'**
  String get fieldPurchaseDate;

  /// No description provided for @fieldPurchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get fieldPurchasePrice;

  /// No description provided for @fieldCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get fieldCurrency;

  /// No description provided for @fieldSellerName.
  ///
  /// In en, this message translates to:
  /// **'Shop / seller'**
  String get fieldSellerName;

  /// No description provided for @fieldSellerPhone.
  ///
  /// In en, this message translates to:
  /// **'Shop phone'**
  String get fieldSellerPhone;

  /// No description provided for @fieldSellerAddress.
  ///
  /// In en, this message translates to:
  /// **'Shop address'**
  String get fieldSellerAddress;

  /// No description provided for @fieldWarrantyMode.
  ///
  /// In en, this message translates to:
  /// **'How to track warranty'**
  String get fieldWarrantyMode;

  /// No description provided for @fieldDurationValue.
  ///
  /// In en, this message translates to:
  /// **'How long'**
  String get fieldDurationValue;

  /// No description provided for @fieldDurationUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get fieldDurationUnit;

  /// No description provided for @fieldManualExpiry.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get fieldManualExpiry;

  /// No description provided for @fieldWarrantyNotes.
  ///
  /// In en, this message translates to:
  /// **'Warranty notes'**
  String get fieldWarrantyNotes;

  /// No description provided for @fieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Extra notes'**
  String get fieldNotes;

  /// No description provided for @fieldReminderEnabled.
  ///
  /// In en, this message translates to:
  /// **'Remind me before it ends'**
  String get fieldReminderEnabled;

  /// No description provided for @fieldExpiryPreview.
  ///
  /// In en, this message translates to:
  /// **'Warranty ends on'**
  String get fieldExpiryPreview;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Needed'**
  String get requiredField;

  /// No description provided for @validationNameBlank.
  ///
  /// In en, this message translates to:
  /// **'Please type an item name.'**
  String get validationNameBlank;

  /// No description provided for @validationPurchaseDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please pick a valid buy date.'**
  String get validationPurchaseDateInvalid;

  /// No description provided for @validationDurationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter how many months or years.'**
  String get validationDurationInvalid;

  /// No description provided for @validationDurationUnitMissing.
  ///
  /// In en, this message translates to:
  /// **'Pick months or years.'**
  String get validationDurationUnitMissing;

  /// No description provided for @validationManualExpiryInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please pick a valid end date.'**
  String get validationManualExpiryInvalid;

  /// No description provided for @warrantyModeDuration.
  ///
  /// In en, this message translates to:
  /// **'From buy date (months/years)'**
  String get warrantyModeDuration;

  /// No description provided for @warrantyModeManual.
  ///
  /// In en, this message translates to:
  /// **'I know the end date'**
  String get warrantyModeManual;

  /// No description provided for @warrantyModeNone.
  ///
  /// In en, this message translates to:
  /// **'No warranty'**
  String get warrantyModeNone;

  /// No description provided for @warrantyModeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get warrantyModeUnknown;

  /// No description provided for @durationUnitMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get durationUnitMonths;

  /// No description provided for @durationUnitYears.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get durationUnitYears;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Still covered'**
  String get statusActive;

  /// No description provided for @statusExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Ending soon'**
  String get statusExpiringSoon;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get statusExpired;

  /// No description provided for @statusNoWarranty.
  ///
  /// In en, this message translates to:
  /// **'No warranty'**
  String get statusNoWarranty;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get statusUnknown;

  /// No description provided for @daysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String daysRemaining(int days);

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String expiresOn(String date);

  /// No description provided for @purchasedOn.
  ///
  /// In en, this message translates to:
  /// **'Bought {date}'**
  String purchasedOn(String date);

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Item details'**
  String get detailsTitle;

  /// No description provided for @expiryExplanation.
  ///
  /// In en, this message translates to:
  /// **'This date comes from what you entered. We don’t check the brand’s rules.'**
  String get expiryExplanation;

  /// No description provided for @categoryMobilePhones.
  ///
  /// In en, this message translates to:
  /// **'Phones'**
  String get categoryMobilePhones;

  /// No description provided for @categoryComputersLaptops.
  ///
  /// In en, this message translates to:
  /// **'Computers & laptops'**
  String get categoryComputersLaptops;

  /// No description provided for @categoryTvsEntertainment.
  ///
  /// In en, this message translates to:
  /// **'TV & entertainment'**
  String get categoryTvsEntertainment;

  /// No description provided for @categoryHomeAppliances.
  ///
  /// In en, this message translates to:
  /// **'Home appliances'**
  String get categoryHomeAppliances;

  /// No description provided for @categoryKitchenAppliances.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get categoryKitchenAppliances;

  /// No description provided for @categoryFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get categoryFurniture;

  /// No description provided for @categoryVehiclesAccessories.
  ///
  /// In en, this message translates to:
  /// **'Vehicles & accessories'**
  String get categoryVehiclesAccessories;

  /// No description provided for @categoryToolsEquipment.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get categoryToolsEquipment;

  /// No description provided for @categoryFashionAccessories.
  ///
  /// In en, this message translates to:
  /// **'Fashion'**
  String get categoryFashionAccessories;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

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

  /// No description provided for @settingsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get settingsAppVersion;

  /// No description provided for @settingsOptionSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsOptionSystem;

  /// No description provided for @settingsOptionLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsOptionLight;

  /// No description provided for @settingsOptionDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsOptionDark;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageBangla.
  ///
  /// In en, this message translates to:
  /// **'Bangla'**
  String get settingsLanguageBangla;

  /// No description provided for @optionalLabel.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optionalLabel;

  /// No description provided for @attachmentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No receipt or warranty photos yet.'**
  String get attachmentsEmpty;

  /// No description provided for @attachmentsAfterSave.
  ///
  /// In en, this message translates to:
  /// **'After you save, open the item to add receipt photos.'**
  String get attachmentsAfterSave;

  /// No description provided for @attachmentAddReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add receipt photo'**
  String get attachmentAddReceipt;

  /// No description provided for @attachmentAddWarrantyCard.
  ///
  /// In en, this message translates to:
  /// **'Add warranty card'**
  String get attachmentAddWarrantyCard;

  /// No description provided for @attachmentTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get attachmentTakePhoto;

  /// No description provided for @attachmentPickGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get attachmentPickGallery;

  /// No description provided for @attachmentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get attachmentRemove;

  /// No description provided for @attachmentPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get attachmentPreviewTitle;

  /// No description provided for @attachmentPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Photo access is off. You can turn it on in phone Settings.'**
  String get attachmentPermissionDenied;

  /// No description provided for @attachmentFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save that photo. Please try again.'**
  String get attachmentFailed;

  /// No description provided for @attachmentStorageFull.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage on this phone.'**
  String get attachmentStorageFull;

  /// No description provided for @attachmentKindReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get attachmentKindReceipt;

  /// No description provided for @attachmentKindWarrantyCard.
  ///
  /// In en, this message translates to:
  /// **'Warranty card'**
  String get attachmentKindWarrantyCard;

  /// No description provided for @attachmentKindProductPhoto.
  ///
  /// In en, this message translates to:
  /// **'Item photo'**
  String get attachmentKindProductPhoto;

  /// No description provided for @attachmentKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other photo'**
  String get attachmentKindOther;

  /// No description provided for @openSystemSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSystemSettings;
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
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
