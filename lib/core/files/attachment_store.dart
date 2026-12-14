import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Copies receipt/warranty images into app-private storage.
///
/// Relative paths are stored in the database; this class owns the files.
class AttachmentStore {
  AttachmentStore({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  /// Soft limit to keep receipts usable without filling device storage.
  static const int maxBytes = 10 * 1024 * 1024;

  Future<Directory> rootDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'attachments'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> resolveFile(String relativePath) async {
    final docs = await getApplicationDocumentsDirectory();
    final normalized = p.normalize(relativePath);
    if (normalized.contains('..')) {
      throw ArgumentError('Invalid attachment path');
    }
    return File(p.join(docs.path, normalized));
  }

  /// Copies [sourcePath] into `attachments/<productId>/<id>.<ext>`.
  Future<StoredAttachment> importFile({
    required String sourcePath,
    required String productId,
    String? displayName,
    String? mimeType,
  }) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw const AttachmentStoreException.notFound();
    }

    final length = await source.length();
    if (length <= 0) {
      throw const AttachmentStoreException.invalid();
    }
    if (length > maxBytes) {
      throw const AttachmentStoreException.tooLarge();
    }

    final id = _uuid.v4();
    final ext = _extensionFor(sourcePath, mimeType);
    final relativePath = p.join('attachments', productId, '$id$ext');
    final destination = await resolveFile(relativePath);
    await destination.parent.create(recursive: true);

    try {
      await source.copy(destination.path);
    } on FileSystemException catch (e) {
      if (_looksLikeNoSpace(e)) {
        throw const AttachmentStoreException.storageFull();
      }
      throw const AttachmentStoreException.failed();
    }

    return StoredAttachment(
      id: id,
      relativePath: relativePath.replaceAll('\\', '/'),
      mimeType: mimeType ?? _mimeForExtension(ext),
      fileSizeBytes: length,
      displayName: displayName ?? p.basename(sourcePath),
    );
  }

  /// Writes [bytes] to an app-private relative path (used by backup restore).
  Future<void> writeRelativeBytes({
    required String relativePath,
    required List<int> bytes,
  }) async {
    final normalized = p.normalize(relativePath).replaceAll('\\', '/');
    if (normalized.contains('..') || !normalized.startsWith('attachments/')) {
      throw ArgumentError('Invalid attachment path');
    }
    final destination = await resolveFile(normalized);
    await destination.parent.create(recursive: true);
    await destination.writeAsBytes(bytes, flush: true);
  }

  Future<void> deleteRelativePaths(Iterable<String> relativePaths) async {
    for (final relative in relativePaths) {
      try {
        final file = await resolveFile(relative);
        if (await file.exists()) {
          await file.delete();
        }
        final parent = file.parent;
        if (await parent.exists()) {
          final remaining = parent.listSync();
          if (remaining.isEmpty) {
            await parent.delete();
          }
        }
      } catch (_) {
        // Best-effort cleanup; DB row is already gone.
      }
    }
  }

  String _extensionFor(String path, String? mimeType) {
    final fromPath = p.extension(path).toLowerCase();
    if (fromPath.isNotEmpty && fromPath.length <= 5) return fromPath;
    return switch (mimeType) {
      'image/png' => '.png',
      'image/webp' => '.webp',
      'image/heic' => '.heic',
      _ => '.jpg',
    };
  }

  String _mimeForExtension(String ext) {
    return switch (ext.toLowerCase()) {
      '.png' => 'image/png',
      '.webp' => 'image/webp',
      '.heic' => 'image/heic',
      _ => 'image/jpeg',
    };
  }

  bool _looksLikeNoSpace(FileSystemException e) {
    final message = e.message.toLowerCase();
    return message.contains('no space') ||
        message.contains('enospc') ||
        message.contains('not enough space');
  }
}

class StoredAttachment {
  const StoredAttachment({
    required this.id,
    required this.relativePath,
    required this.mimeType,
    required this.fileSizeBytes,
    this.displayName,
  });

  final String id;
  final String relativePath;
  final String mimeType;
  final int fileSizeBytes;
  final String? displayName;
}

enum AttachmentStoreErrorKind {
  notFound,
  invalid,
  tooLarge,
  storageFull,
  failed,
}

class AttachmentStoreException implements Exception {
  const AttachmentStoreException._(this.kind);
  const AttachmentStoreException.notFound()
    : this._(AttachmentStoreErrorKind.notFound);
  const AttachmentStoreException.invalid()
    : this._(AttachmentStoreErrorKind.invalid);
  const AttachmentStoreException.tooLarge()
    : this._(AttachmentStoreErrorKind.tooLarge);
  const AttachmentStoreException.storageFull()
    : this._(AttachmentStoreErrorKind.storageFull);
  const AttachmentStoreException.failed()
    : this._(AttachmentStoreErrorKind.failed);

  final AttachmentStoreErrorKind kind;
}
