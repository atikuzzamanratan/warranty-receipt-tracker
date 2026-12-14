import 'attachment_kind.dart';

class Attachment {
  const Attachment({
    required this.id,
    required this.productId,
    required this.kind,
    required this.relativePath,
    required this.mimeType,
    required this.fileSizeBytes,
    required this.createdAt,
    this.displayName,
  });

  final String id;
  final String productId;
  final AttachmentKind kind;
  final String relativePath;
  final String mimeType;
  final int fileSizeBytes;
  final String? displayName;
  final DateTime createdAt;
}

class NewAttachment {
  const NewAttachment({
    required this.kind,
    required this.relativePath,
    required this.mimeType,
    required this.fileSizeBytes,
    this.displayName,
    this.id,
  });

  final String? id;
  final AttachmentKind kind;
  final String relativePath;
  final String mimeType;
  final int fileSizeBytes;
  final String? displayName;
}
