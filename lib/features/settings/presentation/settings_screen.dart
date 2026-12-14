import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/app_info.dart';
import '../../../app/app_scope.dart';
import '../../../app/router/app_router.dart';
import '../../../core/backup/backup_models.dart';
import '../../../core/backup/backup_service.dart';
import '../../../core/monetization/entitlement_service.dart';
import '../../../core/ui/screen_insets.dart';
import '../../../l10n/app_localizations.dart';
import '../../monetization/presentation/pro_upgrade_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scope = AppScope.of(context);
    final settings = scope.settings;
    final entitlements = scope.entitlements;
    final timeFormat = DateFormat.jm(
      Localizations.localeOf(context).toString(),
    );
    final reminderTime = DateTime(
      2026,
      1,
      1,
      settings.reminderHour,
      settings.reminderMinute,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: ScreenInsets.scroll(
          context: context,
          horizontal: 0,
          top: 0,
          bottom: 16,
        ),
        children: [
          _SectionHeader(l10n.settingsSectionAppearance),
          ListTile(
            title: Text(l10n.settingsLanguage),
            subtitle: Text(_localeLabel(l10n, settings.localeOverride)),
            trailing: DropdownButton<String>(
              value: _localeValue(settings.localeOverride),
              items: [
                DropdownMenuItem(
                  value: 'system',
                  child: Text(l10n.settingsOptionSystem),
                ),
                DropdownMenuItem(
                  value: 'en',
                  child: Text(l10n.settingsLanguageEnglish),
                ),
                DropdownMenuItem(
                  value: 'bn',
                  child: Text(l10n.settingsLanguageBangla),
                ),
              ],
              onChanged: (value) async {
                if (value == null) return;
                final locale = value == 'system' ? null : Locale(value);
                await settings.setLocaleOverride(locale);
                scope.refresh(syncReminders: true);
              },
            ),
          ),
          ListTile(
            title: Text(l10n.settingsTheme),
            subtitle: Text(_themeLabel(l10n, settings.themeMode)),
            trailing: DropdownButton<ThemeMode>(
              value: settings.themeMode,
              items: [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text(l10n.settingsOptionSystem),
                ),
                DropdownMenuItem(
                  value: ThemeMode.light,
                  child: Text(l10n.settingsOptionLight),
                ),
                DropdownMenuItem(
                  value: ThemeMode.dark,
                  child: Text(l10n.settingsOptionDark),
                ),
              ],
              onChanged: (mode) async {
                if (mode == null) return;
                await settings.setThemeMode(mode);
                scope.refresh();
              },
            ),
          ),
          const Divider(),
          _SectionHeader(l10n.settingsSectionPreferences),
          ListTile(
            title: Text(l10n.settingsCurrency),
            subtitle: Text(settings.defaultCurrencyCode),
            trailing: DropdownButton<String>(
              value:
                  AppInfo.supportedCurrencyCodes.contains(
                    settings.defaultCurrencyCode,
                  )
                  ? settings.defaultCurrencyCode
                  : AppInfo.supportedCurrencyCodes.first,
              items: [
                for (final code in AppInfo.supportedCurrencyCodes)
                  DropdownMenuItem(value: code, child: Text(code)),
              ],
              onChanged: (code) async {
                if (code == null) return;
                await settings.setDefaultCurrencyCode(code);
                scope.refresh();
              },
            ),
          ),
          ListTile(
            title: Text(l10n.settingsExpiringSoon),
            subtitle: Text(
              l10n.settingsExpiringSoonOption(settings.expiringSoonDays),
            ),
            trailing: DropdownButton<int>(
              value: settings.expiringSoonDays,
              items: [
                for (final days in AppInfo.supportedExpiringSoonDays)
                  DropdownMenuItem(
                    value: days,
                    child: Text(l10n.settingsExpiringSoonOption(days)),
                  ),
              ],
              onChanged: (days) async {
                if (days == null) return;
                await settings.setExpiringSoonDays(days);
                scope.refresh();
              },
            ),
          ),
          ListTile(
            title: Text(l10n.settingsReminderTime),
            subtitle: Text(timeFormat.format(reminderTime)),
            trailing: const Icon(Icons.schedule),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: settings.reminderTimeOfDay,
              );
              if (picked == null) return;
              await settings.setReminderTime(
                hour: picked.hour,
                minute: picked.minute,
              );
              scope.refresh(syncReminders: true);
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              l10n.settingsReminderOffsets,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l10n.settingsReminderOffsetsHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Wrap(
              spacing: 8,
              children: [
                for (final days in AppInfo.supportedReminderOffsetsDays)
                  FilterChip(
                    label: Text(l10n.settingsReminderOffsetDays(days)),
                    selected: settings.defaultReminderOffsetsDays.contains(
                      days,
                    ),
                    onSelected: (selected) async {
                      final next = [...settings.defaultReminderOffsetsDays];
                      if (selected) {
                        if (!next.contains(days)) next.add(days);
                      } else {
                        next.remove(days);
                      }
                      await settings.setDefaultReminderOffsetsDays(next);
                      scope.refresh();
                    },
                  ),
              ],
            ),
          ),
          const Divider(),
          _SectionHeader(l10n.settingsSectionBackup),
          ListTile(
            title: Text(l10n.settingsBackupExport),
            subtitle: Text(l10n.settingsBackupExportSubtitle),
            leading: const Icon(Icons.upload_file_outlined),
            onTap: () => _exportBackup(context),
          ),
          ListTile(
            title: Text(l10n.settingsBackupImport),
            subtitle: Text(l10n.settingsBackupImportSubtitle),
            leading: const Icon(Icons.download_outlined),
            onTap: () => _importBackup(context),
          ),
          const Divider(),
          _ProSettingsSection(entitlements: entitlements),
          const Divider(),
          _SectionHeader(l10n.settingsSectionAbout),
          ListTile(
            title: Text(l10n.settingsArchive),
            subtitle: Text(l10n.settingsArchiveSubtitle),
            leading: const Icon(Icons.inventory_2_outlined),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.archive),
          ),
          ListTile(
            title: Text(l10n.settingsPrivacy),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.privacy),
          ),
          ListTile(
            title: Text(l10n.settingsAbout),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.about),
          ),
          ListTile(
            title: Text(l10n.settingsSupport),
            subtitle: const Text(AppInfo.supportEmail),
            trailing: const Icon(Icons.copy),
            onTap: () async {
              await Clipboard.setData(
                const ClipboardData(text: AppInfo.supportEmail),
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.settingsSupportEmailCopied)),
              );
            },
          ),
          ListTile(
            title: Text(l10n.settingsAppVersion),
            subtitle: const Text(AppInfo.versionLabel),
          ),
        ],
      ),
    );
  }

  static Future<void> _exportBackup(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupExportConfirmTitle),
        content: Text(l10n.backupExportConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.backupExportAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      final scope = AppScope.of(context);
      final service = BackupService(
        products: scope.products,
        settings: scope.settings,
      );
      final file = await service.exportToTempFile();
      if (!context.mounted) return;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: l10n.settingsBackupExport,
          text: l10n.backupExportSuccess,
        ),
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.backupExportSuccess)),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    }
  }

  static Future<void> _importBackup(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final mode = await showDialog<BackupRestoreMode>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupImportConfirmTitle),
        content: Text(l10n.backupImportConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, BackupRestoreMode.merge),
            child: Text(l10n.backupImportMerge),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, BackupRestoreMode.replace),
            child: Text(l10n.backupImportReplace),
          ),
        ],
      ),
    );
    if (mode == null || !context.mounted) return;

    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['wkbackup', 'zip'],
    );
    final path = picked?.path;
    if (path == null || !context.mounted) return;

    try {
      final scope = AppScope.of(context);
      final service = BackupService(
        products: scope.products,
        settings: scope.settings,
      );
      final result = await service.restoreFromFile(path: path, mode: mode);
      scope.refresh(syncReminders: true);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.backupImportSuccess(result.importedProducts)),
        ),
      );
    } on BackupException catch (e) {
      if (!context.mounted) return;
      final message = switch (e.code) {
        BackupErrorCode.unsupportedVersion => l10n.backupImportUnsupported,
        BackupErrorCode.corrupt ||
        BackupErrorCode.missingManifest => l10n.backupImportCorrupt,
        _ => l10n.errorGeneric,
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    }
  }

  static String _localeValue(Locale? locale) =>
      locale?.languageCode ?? 'system';

  static String _localeLabel(AppLocalizations l10n, Locale? locale) {
    return switch (locale?.languageCode) {
      'en' => l10n.settingsLanguageEnglish,
      'bn' => l10n.settingsLanguageBangla,
      _ => l10n.settingsOptionSystem,
    };
  }

  static String _themeLabel(AppLocalizations l10n, ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => l10n.settingsOptionLight,
      ThemeMode.dark => l10n.settingsOptionDark,
      ThemeMode.system => l10n.settingsOptionSystem,
    };
  }
}

class _ProSettingsSection extends StatelessWidget {
  const _ProSettingsSection({required this.entitlements});

  final EntitlementService? entitlements;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final service = entitlements;
    if (service == null) {
      return _proBody(context, l10n, null);
    }
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => _proBody(context, l10n, service),
    );
  }

  Widget _proBody(
    BuildContext context,
    AppLocalizations l10n,
    EntitlementService? entitlements,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(l10n.settingsSectionPro),
        ListTile(
          title: Text(l10n.settingsProTitle),
          subtitle: Text(
            entitlements?.isPro == true
                ? l10n.settingsProStatusPro
                : l10n.settingsProStatusFree,
          ),
        ),
        if (entitlements?.isPro != true) ...[
          ListTile(
            title: Text(l10n.settingsProBuy),
            subtitle: Text(
              entitlements?.priceLabel ?? l10n.settingsProPriceUnknown,
            ),
            trailing: entitlements?.busy == true
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.workspace_premium_outlined),
            onTap: entitlements?.busy == true
                ? null
                : () => purchaseProFromSettings(context),
          ),
          ListTile(
            title: Text(l10n.settingsProRestore),
            trailing: const Icon(Icons.restore),
            onTap: entitlements?.busy == true
                ? null
                : () => restorePurchasesFromSettings(context),
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
