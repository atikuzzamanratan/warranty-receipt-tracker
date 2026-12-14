import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warranty_keeper/core/settings/app_settings_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('defaults to system theme and locale', () async {
    final store = await AppSettingsStore.create();
    expect(store.themeMode, ThemeMode.system);
    expect(store.localeOverride, isNull);
    expect(store.onboardingCompleted, isFalse);
    expect(store.defaultCurrencyCode, 'BDT');
    expect(store.expiringSoonDays, 30);
    expect(store.reminderHour, 9);
    expect(store.reminderMinute, 0);
    expect(store.defaultReminderOffsetsDays, [30, 7, 1]);
  });

  test('persists theme and locale overrides', () async {
    final store = await AppSettingsStore.create();

    await store.setThemeMode(ThemeMode.dark);
    await store.setLocaleOverride(const Locale('bn'));
    await store.setOnboardingCompleted(true);

    expect(store.themeMode, ThemeMode.dark);
    expect(store.localeOverride?.languageCode, 'bn');
    expect(store.onboardingCompleted, isTrue);

    await store.setLocaleOverride(null);
    expect(store.localeOverride, isNull);
  });

  test('persists preference defaults', () async {
    final store = await AppSettingsStore.create();

    await store.setDefaultCurrencyCode('usd');
    await store.setExpiringSoonDays(14);
    await store.setReminderTime(hour: 18, minute: 30);
    await store.setDefaultReminderOffsetsDays([30, 1]);

    expect(store.defaultCurrencyCode, 'USD');
    expect(store.expiringSoonDays, 14);
    expect(store.reminderHour, 18);
    expect(store.reminderMinute, 30);
    expect(store.defaultReminderOffsetsDays, [30, 1]);
  });

  test('rejects empty reminder offsets by restoring defaults', () async {
    final store = await AppSettingsStore.create();
    await store.setDefaultReminderOffsetsDays([]);
    expect(store.defaultReminderOffsetsDays, [30, 7, 1]);
  });
}
