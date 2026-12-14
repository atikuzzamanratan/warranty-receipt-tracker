import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../app/app_info.dart';
import '../../features/products/application/products_controller.dart';
import '../../features/products/domain/attachment.dart';
import '../../features/products/domain/attachment_kind.dart';
import '../../features/products/domain/product.dart';
import '../../features/products/domain/product_repository.dart';
import '../../features/warranties/domain/calendar_date.dart';
import '../../features/warranties/domain/warranty_duration_unit.dart';
import '../../features/warranties/domain/warranty_mode.dart';
import '../files/attachment_store.dart';
import '../settings/app_settings_store.dart';
import 'backup_models.dart';

/// Creates and restores versioned local backup archives (zip).
class BackupService {
  BackupService({
    required ProductsController products,
    required this.settings,
    AttachmentStore? attachmentStore,
  }) : _products = products,
       _attachments = attachmentStore ?? products.attachmentStore;

  final ProductsController _products;
  final AppSettingsStore settings;
  final AttachmentStore _attachments;

  ProductRepository get _repo => _products.repository;

  /// Builds a zip backup file in the temp directory and returns its path.
  Future<File> exportToTempFile() async {
    final active = await _repo.listProducts(includeAttachments: true);
    final archived = await _repo.listProducts(
      includeAttachments: true,
      archivedOnly: true,
    );
    final all = [...active, ...archived];

    final productMaps = <Map<String, Object?>>[];
    final archive = Archive();
    var attachmentCount = 0;

    for (final product in all) {
      final attachmentMaps = <Map<String, Object?>>[];
      for (final attachment in product.attachments) {
        final relative = attachment.relativePath.replaceAll('\\', '/');
        _assertSafeAttachmentPath(relative);
        final file = await _attachments.resolveFile(relative);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          final zipPath = '$kBackupAttachmentsDir/${attachment.id}${p.extension(relative)}';
          archive.addFile(ArchiveFile(zipPath, bytes.length, bytes));
          attachmentCount++;
          attachmentMaps.add(_attachmentToJson(attachment, zipPath));
        } else {
          attachmentMaps.add(_attachmentToJson(attachment, null));
        }
      }
      productMaps.add(_productToJson(product, attachmentMaps));
    }

    final manifest = BackupManifest(
      formatVersion: kBackupFormatVersion,
      appVersion: AppInfo.versionLabel,
      exportedAt: DateTime.now().toUtc(),
      recordCount: all.length,
      attachmentCount: attachmentCount,
    );

    _addJson(archive, kBackupManifestFile, manifest.toJson());
    _addJson(archive, kBackupProductsFile, {'products': productMaps});
    _addJson(archive, kBackupSettingsFile, settingsSnapshot());

    final encoded = ZipEncoder().encode(archive);
    if (encoded.isEmpty) {
      throw const BackupException(BackupErrorCode.failed, 'zip encode failed');
    }

    final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-');
    final dir = await getTemporaryDirectory();
    final out = File(
      p.join(dir.path, 'warranty-keeper-backup-$stamp.wkbackup'),
    );
    await out.writeAsBytes(Uint8List.fromList(encoded), flush: true);
    return out;
  }

  /// Restores from a `.wkbackup` / `.zip` file.
  Future<BackupRestoreResult> restoreFromFile({
    required String path,
    required BackupRestoreMode mode,
  }) async {
    final file = File(path);
    if (!await file.exists()) {
      throw const BackupException(BackupErrorCode.corrupt, 'file missing');
    }

    Archive archive;
    try {
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        throw const BackupException(BackupErrorCode.corrupt, 'empty file');
      }
      archive = ZipDecoder().decodeBytes(bytes);
    } on BackupException {
      rethrow;
    } catch (e) {
      throw BackupException(BackupErrorCode.corrupt, e.toString());
    }

    final manifestBytes = _fileBytes(archive, kBackupManifestFile);
    if (manifestBytes == null) {
      throw const BackupException(
        BackupErrorCode.corrupt,
        'manifest missing',
      );
    }

    late final BackupManifest manifest;
    late final List<dynamic> productList;
    try {
      manifest = BackupManifest.fromJson(
        jsonDecode(utf8.decode(manifestBytes)) as Map<String, Object?>,
      );
      if (manifest.formatVersion != kBackupFormatVersion) {
        throw BackupException(
          BackupErrorCode.unsupportedVersion,
          'v${manifest.formatVersion}',
        );
      }
      final productsBytes = _fileBytes(archive, kBackupProductsFile);
      if (productsBytes == null) {
        throw const BackupException(BackupErrorCode.corrupt, 'products missing');
      }
      final productsJson =
          jsonDecode(utf8.decode(productsBytes)) as Map<String, Object?>;
      productList = productsJson['products'] as List<dynamic>? ?? const [];
    } on BackupException {
      rethrow;
    } catch (e) {
      throw BackupException(BackupErrorCode.corrupt, e.toString());
    }

    if (mode == BackupRestoreMode.replace) {
      await _wipeAllProducts();
    }

    var imported = 0;
    var skipped = 0;
    var attachmentsRestored = 0;

    for (final raw in productList) {
      if (raw is! Map) {
        skipped++;
        continue;
      }
      final map = Map<String, Object?>.from(raw);
      try {
        final productId = map['id'] as String?;
        if (productId == null || productId.isEmpty) {
          skipped++;
          continue;
        }

        final existing = await _repo.getProduct(productId);
        final draft = _productFromJson(map);

        if (existing == null) {
          await _repo.createProduct(_toNewProduct(draft));
        } else if (mode == BackupRestoreMode.merge) {
          await _repo.updateProduct(
            draft.copyWith(
              attachments: existing.attachments,
              updatedAt: DateTime.now().toUtc(),
            ),
          );
        } else {
          await _repo.updateProduct(
            draft.copyWith(
              attachments: existing.attachments,
              updatedAt: DateTime.now().toUtc(),
            ),
          );
        }

        // Re-apply archive flag after create/update.
        final reloaded = await _repo.getProduct(productId);
        if (reloaded != null) {
          if (draft.isArchived && !reloaded.isArchived) {
            await _repo.archiveProduct(productId);
          } else if (!draft.isArchived && reloaded.isArchived) {
            await _repo.restoreProduct(productId);
          }
        }

        final attachmentMaps =
            map['attachments'] as List<dynamic>? ?? const [];
        for (final aRaw in attachmentMaps) {
          if (aRaw is! Map) continue;
          final aMap = Map<String, Object?>.from(aRaw);
          final restored = await _restoreAttachment(
            archive: archive,
            productId: productId,
            map: aMap,
          );
          if (restored) attachmentsRestored++;
        }

        imported++;
      } catch (_) {
        skipped++;
      }
    }

    // Optional settings restore on replace.
    if (mode == BackupRestoreMode.replace) {
      final settingsBytes = _fileBytes(archive, kBackupSettingsFile);
      if (settingsBytes != null) {
        try {
          await _applySettings(
            jsonDecode(utf8.decode(settingsBytes)) as Map<String, Object?>,
          );
        } catch (_) {
          // Settings are best-effort.
        }
      }
    }

    await _products.reconcileReminders();
    _products.refresh();

    return BackupRestoreResult(
      manifest: manifest,
      importedProducts: imported,
      skippedProducts: skipped,
      restoredAttachments: attachmentsRestored,
    );
  }

  Future<void> _wipeAllProducts() async {
    final active = await _repo.listProducts();
    final archived = await _repo.listProducts(archivedOnly: true);
    for (final product in [...active, ...archived]) {
      final paths = await _repo.permanentlyDeleteProduct(product.id);
      await _attachments.deleteRelativePaths(paths);
    }
  }

  Future<bool> _restoreAttachment({
    required Archive archive,
    required String productId,
    required Map<String, Object?> map,
  }) async {
    final id = map['id'] as String?;
    final kindName = map['kind'] as String?;
    final mimeType = map['mimeType'] as String? ?? 'application/octet-stream';
    final displayName = map['displayName'] as String?;
    final zipPath = map['backupPath'] as String?;
    if (id == null || kindName == null) return false;

    final existing = await _repo.listAttachments(productId);
    if (existing.any((a) => a.id == id)) {
      return false;
    }

    String relativePath;
    var fileSize = map['fileSizeBytes'] as int? ?? 0;

    if (zipPath != null && zipPath.isNotEmpty) {
      _assertSafeZipPath(zipPath);
      final bytes = _fileBytes(archive, zipPath);
      if (bytes == null) return false;
      final ext = p.extension(zipPath);
      relativePath = p.join('attachments', productId, '$id$ext')
          .replaceAll('\\', '/');
      _assertSafeAttachmentPath(relativePath);
      await _attachments.writeRelativeBytes(
        relativePath: relativePath,
        bytes: bytes,
      );
      fileSize = bytes.length;
    } else {
      // Metadata-only; skip file.
      return false;
    }

    final kind = AttachmentKind.values.byName(kindName);
    await _repo.addAttachment(
      productId,
      NewAttachment(
        id: id,
        kind: kind,
        relativePath: relativePath,
        mimeType: mimeType,
        fileSizeBytes: fileSize,
        displayName: displayName,
      ),
    );
    return true;
  }

  Map<String, Object?> settingsSnapshot() => {
    'defaultCurrencyCode': settings.defaultCurrencyCode,
    'expiringSoonDays': settings.expiringSoonDays,
    'reminderHour': settings.reminderHour,
    'reminderMinute': settings.reminderMinute,
    'defaultReminderOffsetsDays': settings.defaultReminderOffsetsDays,
    'themeMode': settings.themeMode.name,
    'localeOverride': settings.localeOverride?.languageCode,
  };

  Future<void> _applySettings(Map<String, Object?> json) async {
    final currency = json['defaultCurrencyCode'] as String?;
    if (currency != null &&
        AppInfo.supportedCurrencyCodes.contains(currency)) {
      await settings.setDefaultCurrencyCode(currency);
    }
    final soon = json['expiringSoonDays'] as int?;
    if (soon != null && AppInfo.supportedExpiringSoonDays.contains(soon)) {
      await settings.setExpiringSoonDays(soon);
    }
    final hour = json['reminderHour'] as int?;
    final minute = json['reminderMinute'] as int?;
    if (hour != null && minute != null) {
      await settings.setReminderTime(hour: hour, minute: minute);
    }
    final offsets = json['defaultReminderOffsetsDays'];
    if (offsets is List) {
      await settings.setDefaultReminderOffsetsDays(
        offsets.map((e) => (e as num).toInt()).toList(),
      );
    }
  }

  static void _addJson(
    Archive archive,
    String name,
    Map<String, Object?> json,
  ) {
    final bytes = utf8.encode(const JsonEncoder.withIndent('  ').convert(json));
    archive.addFile(ArchiveFile(name, bytes.length, bytes));
  }

  static List<int>? _fileBytes(Archive archive, String name) {
    final normalized = name.replaceAll('\\', '/');
    for (final file in archive.files) {
      if (!file.isFile) continue;
      if (file.name.replaceAll('\\', '/') == normalized) {
        return file.content as List<int>;
      }
    }
    return null;
  }

  static void _assertSafeAttachmentPath(String relative) {
    final n = relative.replaceAll('\\', '/');
    if (n.contains('..') || !n.startsWith('attachments/')) {
      throw const BackupException(BackupErrorCode.pathTraversal);
    }
  }

  static void _assertSafeZipPath(String zipPath) {
    final n = zipPath.replaceAll('\\', '/');
    if (n.contains('..') || !n.startsWith('$kBackupAttachmentsDir/')) {
      throw const BackupException(BackupErrorCode.pathTraversal);
    }
  }

  static Map<String, Object?> _productToJson(
    Product product,
    List<Map<String, Object?>> attachments,
  ) {
    return {
      'id': product.id,
      'name': product.name,
      'categoryId': product.categoryId,
      'brand': product.brand,
      'model': product.model,
      'serialNumber': product.serialNumber,
      'purchaseDate': product.purchaseDate.toIso8601String(),
      'purchasePriceMinor': product.purchasePriceMinor,
      'currencyCode': product.currencyCode,
      'sellerName': product.sellerName,
      'sellerPhone': product.sellerPhone,
      'sellerAddress': product.sellerAddress,
      'warrantyMode': product.warrantyMode.name,
      'warrantyDurationValue': product.warrantyDurationValue,
      'warrantyDurationUnit': product.warrantyDurationUnit?.name,
      'warrantyExpiryDate': product.warrantyExpiryDate?.toIso8601String(),
      'warrantyNotes': product.warrantyNotes,
      'notes': product.notes,
      'reminderEnabled': product.reminderEnabled,
      'reminderOffsetsDays': product.reminderOffsetsDays,
      'createdAt': product.createdAt.toUtc().toIso8601String(),
      'updatedAt': product.updatedAt.toUtc().toIso8601String(),
      'archivedAt': product.archivedAt?.toUtc().toIso8601String(),
      'attachments': attachments,
    };
  }

  static Map<String, Object?> _attachmentToJson(
    Attachment attachment,
    String? backupPath,
  ) {
    return {
      'id': attachment.id,
      'kind': attachment.kind.name,
      'relativePath': attachment.relativePath,
      'mimeType': attachment.mimeType,
      'fileSizeBytes': attachment.fileSizeBytes,
      'displayName': attachment.displayName,
      'createdAt': attachment.createdAt.toUtc().toIso8601String(),
      'backupPath': backupPath,
    };
  }

  static Product _productFromJson(Map<String, Object?> json) {
    final mode = WarrantyMode.values.byName(json['warrantyMode'] as String);
    final unitName = json['warrantyDurationUnit'] as String?;
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      serialNumber: json['serialNumber'] as String?,
      purchaseDate: CalendarDate.parseIso(json['purchaseDate'] as String),
      purchasePriceMinor: json['purchasePriceMinor'] as int?,
      currencyCode: json['currencyCode'] as String?,
      sellerName: json['sellerName'] as String?,
      sellerPhone: json['sellerPhone'] as String?,
      sellerAddress: json['sellerAddress'] as String?,
      warrantyMode: mode,
      warrantyDurationValue: json['warrantyDurationValue'] as int?,
      warrantyDurationUnit: unitName == null
          ? null
          : WarrantyDurationUnit.values.byName(unitName),
      warrantyExpiryDate: json['warrantyExpiryDate'] == null
          ? null
          : CalendarDate.parseIso(json['warrantyExpiryDate'] as String),
      warrantyNotes: json['warrantyNotes'] as String?,
      notes: json['notes'] as String?,
      reminderEnabled: json['reminderEnabled'] as bool? ?? true,
      reminderOffsetsDays:
          (json['reminderOffsetsDays'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList(growable: false) ??
          const [30, 7, 1],
      createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
      updatedAt: DateTime.parse(json['updatedAt'] as String).toUtc(),
      archivedAt: json['archivedAt'] == null
          ? null
          : DateTime.parse(json['archivedAt'] as String).toUtc(),
    );
  }

  static NewProduct _toNewProduct(Product product) {
    return NewProduct(
      id: product.id,
      name: product.name,
      categoryId: product.categoryId,
      brand: product.brand,
      model: product.model,
      serialNumber: product.serialNumber,
      purchaseDate: product.purchaseDate,
      purchasePriceMinor: product.purchasePriceMinor,
      currencyCode: product.currencyCode,
      sellerName: product.sellerName,
      sellerPhone: product.sellerPhone,
      sellerAddress: product.sellerAddress,
      warrantyMode: product.warrantyMode,
      warrantyDurationValue: product.warrantyDurationValue,
      warrantyDurationUnit: product.warrantyDurationUnit,
      warrantyExpiryDate: product.warrantyExpiryDate,
      warrantyNotes: product.warrantyNotes,
      notes: product.notes,
      reminderEnabled: product.reminderEnabled,
      reminderOffsetsDays: product.reminderOffsetsDays,
    );
  }
}

class BackupRestoreResult {
  const BackupRestoreResult({
    required this.manifest,
    required this.importedProducts,
    required this.skippedProducts,
    required this.restoredAttachments,
  });

  final BackupManifest manifest;
  final int importedProducts;
  final int skippedProducts;
  final int restoredAttachments;
}
