import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/app_scope.dart';
import '../../../core/files/attachment_store.dart';
import '../../../core/monetization/free_tier_limit_exception.dart';
import '../../../core/ui/screen_insets.dart';
import '../../../l10n/app_localizations.dart';
import '../../monetization/presentation/pro_upgrade_sheet.dart';
import '../domain/attachment.dart';
import '../domain/attachment_kind.dart';
import 'product_l10n.dart';

class AttachmentSection extends StatelessWidget {
  const AttachmentSection({
    required this.productId,
    required this.attachments,
    this.readOnly = false,
    super.key,
  });

  final String productId;
  final List<Attachment> attachments;
  final bool readOnly;

  /// Receipt / warranty docs only — product showcase photos use [ProductPhotosSection].
  List<Attachment> get _docs => attachments
      .where((a) => a.kind != AttachmentKind.productPhoto)
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final docs = _docs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.sectionAttachments,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (docs.isEmpty)
          Text(l10n.attachmentsEmpty)
        else
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: docs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return _AttachmentThumb(
                  attachment: docs[index],
                  readOnly: readOnly,
                );
              },
            ),
          ),
        if (!readOnly) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _add(context, AttachmentKind.receipt),
                icon: const Icon(Icons.receipt_long),
                label: Text(l10n.attachmentAddReceipt),
              ),
              OutlinedButton.icon(
                onPressed: () => _add(context, AttachmentKind.warrantyCard),
                icon: const Icon(Icons.card_membership),
                label: Text(l10n.attachmentAddWarrantyCard),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _add(BuildContext context, AttachmentKind kind) async {
    final l10n = AppLocalizations.of(context);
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.attachmentPermissionDenied)));
      return;
    }

    if (file == null || !context.mounted) return;

    final products = AppScope.of(context).products;
    try {
      await products.addAttachmentFromFile(
        productId: productId,
        sourcePath: file.path,
        kind: kind,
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.attachmentFailed)));
    }
  }
}

class _AttachmentThumb extends StatelessWidget {
  const _AttachmentThumb({required this.attachment, required this.readOnly});

  final Attachment attachment;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final products = AppScope.of(context).products;

    return FutureBuilder<File>(
      future: products.attachmentStore.resolveFile(attachment.relativePath),
      builder: (context, snapshot) {
        final file = snapshot.data;
        return SizedBox(
          width: 96,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Material(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: file == null
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => _AttachmentPreviewPage(
                                      title: attachmentKindLabel(
                                        l10n,
                                        attachment.kind,
                                      ),
                                      file: file,
                                    ),
                                  ),
                                );
                              },
                        child: file == null
                            ? const Center(child: Icon(Icons.image_outlined))
                            : Image.file(file, fit: BoxFit.cover),
                      ),
                    ),
                    if (!readOnly)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Material(
                          color: Theme.of(context).colorScheme.errorContainer,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => _confirmRemove(context),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.close,
                                size: 16,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onErrorContainer,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                attachmentKindLabel(l10n, attachment.kind),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall,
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.attachmentFailed)));
    }
  }
}

class _AttachmentPreviewPage extends StatelessWidget {
  const _AttachmentPreviewPage({required this.title, required this.file});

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
