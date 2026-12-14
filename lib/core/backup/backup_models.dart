/// Backup archive format version. Bump when the JSON shape changes.
const int kBackupFormatVersion = 1;

const String kBackupManifestFile = 'manifest.json';
const String kBackupProductsFile = 'products.json';
const String kBackupSettingsFile = 'settings.json';
const String kBackupAttachmentsDir = 'attachments';

enum BackupRestoreMode { merge, replace }

class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.appVersion,
    required this.exportedAt,
    required this.recordCount,
    required this.attachmentCount,
  });

  final int formatVersion;
  final String appVersion;
  final DateTime exportedAt;
  final int recordCount;
  final int attachmentCount;

  Map<String, Object?> toJson() => {
    'formatVersion': formatVersion,
    'appVersion': appVersion,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'recordCount': recordCount,
    'attachmentCount': attachmentCount,
  };

  factory BackupManifest.fromJson(Map<String, Object?> json) {
    return BackupManifest(
      formatVersion: json['formatVersion'] as int? ?? 0,
      appVersion: json['appVersion'] as String? ?? '',
      exportedAt:
          DateTime.tryParse(json['exportedAt'] as String? ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      recordCount: json['recordCount'] as int? ?? 0,
      attachmentCount: json['attachmentCount'] as int? ?? 0,
    );
  }
}

class BackupException implements Exception {
  const BackupException(this.code, [this.message]);

  final BackupErrorCode code;
  final String? message;

  @override
  String toString() => 'BackupException($code${message == null ? '' : ': $message'})';
}

enum BackupErrorCode {
  unsupportedVersion,
  corrupt,
  missingManifest,
  pathTraversal,
  invalidProduct,
  failed,
}
