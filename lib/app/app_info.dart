/// App identity constants (keep in sync with pubspec `version`).
abstract final class AppInfo {
  static const String versionLabel = '1.0.0+1';
  static const String publisher = 'Lokoj Tech';

  /// Temporary support contact until a public address is confirmed.
  static const String supportEmail = 'support@lokojtech.com';

  static const List<String> supportedCurrencyCodes = [
    'BDT',
    'USD',
    'EUR',
    'INR',
    'GBP',
  ];

  static const List<int> supportedReminderOffsetsDays = [30, 7, 1];

  static const List<int> supportedExpiringSoonDays = [7, 14, 30, 60];
}
