import 'package:flutter/foundation.dart';

import '../../../core/files/attachment_store.dart';
import '../../../core/monetization/entitlement_service.dart';
import '../../../core/notifications/reminder_coordinator.dart';
import '../../../core/notifications/reminder_planner.dart';
import '../domain/attachment.dart';
import '../domain/attachment_kind.dart';
import '../domain/category.dart';
import '../domain/product.dart';
import '../domain/product_repository.dart';

/// Thin app-layer wrapper so UI can refresh after mutations without a heavy DI framework.
class ProductsController extends ChangeNotifier {
  ProductsController(
    this._repository, {
    AttachmentStore? attachmentStore,
    this._reminders,
    this._reminderCopyBuilder,
    this._entitlements,
  }) : _attachmentStore = attachmentStore ?? AttachmentStore();

  final ProductRepository _repository;
  final AttachmentStore _attachmentStore;
  final ReminderCoordinator? _reminders;
  ReminderCopyBuilder? _reminderCopyBuilder;
  final EntitlementService? _entitlements;

  ProductRepository get repository => _repository;
  AttachmentStore get attachmentStore => _attachmentStore;
  ReminderCoordinator? get reminders => _reminders;
  EntitlementService? get entitlements => _entitlements;

  void setReminderCopyBuilder(ReminderCopyBuilder builder) {
    _reminderCopyBuilder = builder;
  }

  /// Force listening screens (Home / My stuff) to reload from the database.
  void refresh() => notifyListeners();

  Future<List<ProductCategory>> listCategories() =>
      _repository.listCategories();

  Future<List<Product>> listProducts({
    ProductSort sort = ProductSort.updatedAtDesc,
    String? categoryId,
    String? searchQuery,
    bool archivedOnly = false,
  }) {
    return _repository.listProducts(
      sort: sort,
      categoryId: categoryId,
      searchQuery: searchQuery,
      archivedOnly: archivedOnly,
    );
  }

  Future<Product?> getProduct(String id) => _repository.getProduct(id);

  Future<Product> createProduct(NewProduct input) async {
    final entitlements = _entitlements;
    if (entitlements != null) {
      final count = (await listProducts()).length;
      entitlements.ensureCanCreateProduct(count);
    }
    final product = await _repository.createProduct(input);
    await _syncReminders(product);
    notifyListeners();
    return product;
  }

  Future<Product> updateProduct(Product product) async {
    final updated = await _repository.updateProduct(product);
    await _syncReminders(updated);
    notifyListeners();
    return updated;
  }

  /// Moves the item to Archive and cancels its OS reminders.
  Future<void> archiveProduct(String id) async {
    final existing = await _repository.getProduct(
      id,
      includeAttachments: false,
    );
    await _repository.archiveProduct(id);
    if (existing != null) {
      await _reminders?.cancelProduct(
        id,
        offsets: existing.reminderOffsetsDays,
      );
    }
    notifyListeners();
  }

  Future<void> restoreProduct(String id) async {
    await _repository.restoreProduct(id);
    final restored = await _repository.getProduct(id);
    if (restored != null) {
      await _syncReminders(restored);
    }
    notifyListeners();
  }

  Future<void> permanentlyDeleteProduct(String id) async {
    final existing = await _repository.getProduct(
      id,
      includeAttachments: false,
    );
    final paths = await _repository.permanentlyDeleteProduct(id);
    await _attachmentStore.deleteRelativePaths(paths);
    if (existing != null) {
      await _reminders?.cancelProduct(
        id,
        offsets: existing.reminderOffsetsDays,
      );
    }
    notifyListeners();
  }

  /// Soft cap for showcase product photos (receipts / warranty cards are separate).
  static const int maxProductPhotos = 3;

  Future<Attachment> addAttachmentFromFile({
    required String productId,
    required String sourcePath,
    required AttachmentKind kind,
    String? displayName,
    String? mimeType,
  }) async {
    final product = await getProduct(productId);
    if (kind == AttachmentKind.productPhoto) {
      final photoCount =
          product?.attachments
              .where((a) => a.kind == AttachmentKind.productPhoto)
              .length ??
          0;
      if (photoCount >= maxProductPhotos) {
        throw StateError('Product photo limit reached ($maxProductPhotos)');
      }
    }

    final entitlements = _entitlements;
    if (entitlements != null) {
      final count = product?.attachments.length ?? 0;
      entitlements.ensureCanAddAttachment(count);
    }

    final stored = await _attachmentStore.importFile(
      sourcePath: sourcePath,
      productId: productId,
      displayName: displayName,
      mimeType: mimeType,
    );
    try {
      final attachment = await _repository.addAttachment(
        productId,
        NewAttachment(
          id: stored.id,
          kind: kind,
          relativePath: stored.relativePath,
          mimeType: stored.mimeType,
          fileSizeBytes: stored.fileSizeBytes,
          displayName: stored.displayName,
        ),
      );
      notifyListeners();
      return attachment;
    } catch (_) {
      await _attachmentStore.deleteRelativePaths([stored.relativePath]);
      rethrow;
    }
  }

  Future<void> removeAttachment(String attachmentId) async {
    final paths = await _repository.removeAttachment(attachmentId);
    await _attachmentStore.deleteRelativePaths(paths);
    notifyListeners();
  }

  Future<void> reconcileReminders() async {
    final reminders = _reminders;
    final copyBuilder = _reminderCopyBuilder;
    if (reminders == null || copyBuilder == null) return;
    final products = await listProducts();
    await reminders.reconcileAll(products, copyBuilder: copyBuilder);
  }

  Future<void> _syncReminders(Product product) async {
    final reminders = _reminders;
    final copyBuilder = _reminderCopyBuilder;
    if (reminders == null || copyBuilder == null) return;
    try {
      await reminders.syncProduct(product, copyBuilder: copyBuilder);
    } catch (_) {
      // Reminder failures must not block saving product data.
    }
  }
}
