import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/app_info.dart';
import '../../features/warranties/domain/reminder_schedule.dart';
import '../../features/warranties/domain/warranty_calculator.dart';
import '../notifications/reminder_planner.dart';

/// Local key-value preferences for app-level settings.
///
/// Product records and attachments stay in SQLite (Drift), not here.
class AppSettingsStore {
  AppSettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _themeModeKey = 'theme_mode';
  static const _localeCodeKey = 'locale_code';
  static const _onboardingCompletedKey = 'onboarding_completed';
  static const _defaultCurrencyKey = 'default_currency';
  static const _expiringSoonDaysKey = 'expiring_soon_days';
  static const _reminderHourKey = 'reminder_hour';
  static const _reminderMinuteKey = 'reminder_minute';
  static const _defaultReminderOffsetsKey = 'default_reminder_offsets';

  static Future<AppSettingsStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettingsStore(prefs);
  }

  ThemeMode get themeMode {
    switch (_prefs.getString(_themeModeKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    return _prefs.setString(_themeModeKey, value);
  }

  /// `null` means follow the device/system locale.
  Locale? get localeOverride {
    final code = _prefs.getString(_localeCodeKey);
    if (code == null || code.isEmpty || code == 'system') {
      return null;
    }
    return Locale(code);
  }

  Future<void> setLocaleOverride(Locale? locale) {
    if (locale == null) {
      return _prefs.setString(_localeCodeKey, 'system');
    }
    return _prefs.setString(_localeCodeKey, locale.languageCode);
  }

  bool get onboardingCompleted =>
      _prefs.getBool(_onboardingCompletedKey) ?? false;

  Future<void> setOnboardingCompleted(bool value) {
    return _prefs.setBool(_onboardingCompletedKey, value);
  }

  String get defaultCurrencyCode {
    final code = _prefs.getString(_defaultCurrencyKey)?.toUpperCase();
    if (code == null || code.isEmpty) {
      return AppInfo.supportedCurrencyCodes.first;
    }
    return code;
  }

  Future<void> setDefaultCurrencyCode(String code) {
    return _prefs.setString(_defaultCurrencyKey, code.toUpperCase());
  }

  int get expiringSoonDays {
    final value = _prefs.getInt(_expiringSoonDaysKey);
    if (value == null || !AppInfo.supportedExpiringSoonDays.contains(value)) {
      return WarrantyCalculator.defaultExpiringSoonDays;
    }
    return value;
  }

  Future<void> setExpiringSoonDays(int days) {
    return _prefs.setInt(_expiringSoonDaysKey, days);
  }

  int get reminderHour {
    final value = _prefs.getInt(_reminderHourKey);
    if (value == null || value < 0 || value > 23) {
      return ReminderPlanner.defaultHour;
    }
    return value;
  }

  int get reminderMinute {
    final value = _prefs.getInt(_reminderMinuteKey);
    if (value == null || value < 0 || value > 59) {
      return ReminderPlanner.defaultMinute;
    }
    return value;
  }

  TimeOfDay get reminderTimeOfDay =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  Future<void> setReminderTime({required int hour, required int minute}) async {
    await _prefs.setInt(_reminderHourKey, hour.clamp(0, 23));
    await _prefs.setInt(_reminderMinuteKey, minute.clamp(0, 59));
  }

  List<int> get defaultReminderOffsetsDays {
    final raw = _prefs.getString(_defaultReminderOffsetsKey);
    if (raw == null || raw.isEmpty) {
      return List<int>.from(ReminderSchedule.defaultOffsetsDays);
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return List<int>.from(ReminderSchedule.defaultOffsetsDays);
      }
      final offsets =
          decoded
              .map((e) => int.tryParse('$e'))
              .whereType<int>()
              .where(AppInfo.supportedReminderOffsetsDays.contains)
              .toSet()
              .toList()
            ..sort((a, b) => b.compareTo(a));
      if (offsets.isEmpty) {
        return List<int>.from(ReminderSchedule.defaultOffsetsDays);
      }
      return offsets;
    } catch (_) {
      return List<int>.from(ReminderSchedule.defaultOffsetsDays);
    }
  }

  Future<void> setDefaultReminderOffsetsDays(List<int> offsets) {
    final cleaned =
        offsets
            .where(AppInfo.supportedReminderOffsetsDays.contains)
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    final value = cleaned.isEmpty
        ? ReminderSchedule.defaultOffsetsDays
        : cleaned;
    return _prefs.setString(_defaultReminderOffsetsKey, jsonEncode(value));
  }
}
