import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/app_scope.dart';
import '../../../core/files/attachment_store.dart';
import '../../../core/monetization/free_tier_limit_exception.dart';
import '../../../core/ui/screen_insets.dart';
import '../../../l10n/app_localizations.dart';
import '../../monetization/presentation/pro_upgrade_sheet.dart';
import '../application/products_controller.dart';
import '../domain/attachment.dart';
import '../domain/attachment_kind.dart';
import 'product_l10n.dart';

/// Max product showcase photos per item (receipts/warranty cards are separate).
const int kMaxProductPhotos = ProductsController.maxProductPhotos;

class ProductPhotosSection extends StatelessWidget {
  const ProductPhotosSection({
    required this.productId,
    required this.attachments,
    this.readOnly = false,
    this.largeGallery = false,
    super.key,
  });

  final String productId;
  final List<Attachment> attachments;
  final bool readOnly;

  /// Larger carousel for the details screen hero area.
  final bool largeGallery;

  List<Attachment> get _photos => attachments
      .where((a) => a.kind == AttachmentKind.productPhoto)
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photos = _photos;
    final canAdd = !readOnly && photos.length < kMaxProductPhotos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.sectionProductPhotos,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (photos.isEmpty)
          _EmptyProductPhotos(
            height: largeGallery ? 180 : 120,
            message: l10n.productPhotosEmpty,
          )
        else
          SizedBox(
            height: largeGallery ? 220 : 120,
            child: PageView.builder(
              controller: PageController(viewportFraction: largeGallery ? 0.92 : 0.85),
              itemCount: photos.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _ProductPhotoCard(
                    attachment: photos[index],
                    readOnly: readOnly,
                    indexLabel: '${index + 1}/${photos.length}',
                  ),
                );
              },
            ),
          ),
        if (!readOnly) ...[
          const SizedBox(height: 12),
          if (canAdd)
            OutlinedButton.icon(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(l10n.attachmentAddProductPhoto),
            )
          else
            Text(
              l10n.attachmentProductPhotoLimit(kMaxProductPhotos),
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ],
    );
  }

  Future<void> _add(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    if (_photos.length >= kMaxProductPhotos) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.attachmentProductPhotoLimit(kMaxProductPhotos)),
        ),
      );
      return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: Text(l10n.attachmentTakePhoto),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(l10n.attachmentPickGallery),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
    if (source == null || !context.mounted) return;

    final picker = ImagePicker();
    XFile? file;
    try {
      file = await picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 2000,
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.attachmentPermissionDenied)),
      );
      return;
    }
    if (file == null || !context.mounted) return;

    final products = AppScope.of(context).products;
    try {
      await products.addAttachmentFromFile(
        productId: productId,
        sourcePath: file.path,
        kind: AttachmentKind.productPhoto,
        displayName: file.name,
        mimeType: file.mimeType,
      );
    } on FreeTierLimitException catch (e) {
      if (!context.mounted) return;
      await showFreeTierLimitDialog(context, e);
    } on AttachmentStoreException catch (e) {
      if (!context.mounted) return;
      final message = switch (e.kind) {
        AttachmentStoreErrorKind.storageFull => l10n.attachmentStorageFull,
        _ => l10n.attachmentFailed,
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.attachmentFailed)));
    }
  }
}

class _EmptyProductPhotos extends StatelessWidget {
  const _EmptyProductPhotos({required this.height, required this.message});

  final double height;
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_outlined, size: 40, color: scheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ProductPhotoCard extends StatelessWidget {
  const _ProductPhotoCard({
    required this.attachment,
    required this.readOnly,
    required this.indexLabel,
  });

  final Attachment attachment;
  final bool readOnly;
  final String indexLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final products = AppScope.of(context).products;
    final scheme = Theme.of(context).colorScheme;

    return FutureBuilder<File>(
      future: products.attachmentStore.resolveFile(attachment.relativePath),
      builder: (context, snapshot) {
        final file = snapshot.data;
        return Material(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              InkWell(
                onTap: file == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => _PhotoPreviewPage(
                              title: attachmentKindLabel(
                                l10n,
                                AttachmentKind.productPhoto,
                              ),
                              file: file,
                            ),
                          ),
                        );
                      },
                child: file == null
                    ? const Center(child: Icon(Icons.image_outlined, size: 48))
                    : Image.file(file, fit: BoxFit.cover),
              ),
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    indexLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              if (!readOnly)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: scheme.errorContainer,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _confirmRemove(context),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          Icons.close,
                          size: 18,
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmRemove(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final products = AppScope.of(context).products;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.attachmentRemove),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await products.removeAttachment(attachment.id);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.attachmentFailed)));
    }
  }
}

class _PhotoPreviewPage extends StatelessWidget {
  const _PhotoPreviewPage({required this.title, required this.file});

  final String title;
  final File file;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: BottomSafeArea(
        child: Center(child: InteractiveViewer(child: Image.file(file))),
      ),
    );
  }
}
