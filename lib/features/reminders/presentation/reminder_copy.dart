import '../../../l10n/app_localizations.dart';

({String title, String body}) reminderNotificationCopy({
  required AppLocalizations l10n,
  required String productName,
  required int daysBeforeExpiry,
}) {
  final body = switch (daysBeforeExpiry) {
    0 => l10n.notificationBodyToday(productName),
    1 => l10n.notificationBodyOneDay(productName),
    _ => l10n.notificationBodyDays(productName, daysBeforeExpiry),
  };
  return (title: l10n.notificationTitle, body: body);
}
