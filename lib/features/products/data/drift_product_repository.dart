import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../warranties/domain/warranty_input.dart';
import '../../warranties/domain/warranty_validator.dart';
import '../domain/attachment.dart';
import '../domain/category.dart';
import '../domain/product.dart';
import '../domain/product_repository.dart';
import 'product_mappers.dart';

class DriftProductRepository implements ProductRepository {
  DriftProductRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  @override
  Future<List<ProductCategory>> listCategories() async {
    final rows = await (_db.select(
      _db.categories,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
    return rows.map(mapCategoryRow).toList(growable: false);
  }

  @override
  Future<Product> createProduct(NewProduct input) async {
    _validateNew(input);

    final id = input.id ?? _uuid.v4();
    final now = DateTime.now().toUtc();
    final expiryIso = expiryIsoForStorage(
      mode: input.warrantyMode,
      purchaseDate: input.purchaseDate,
      durationValue: input.warrantyDurationValue,
      durationUnit: input.warrantyDurationUnit,
      manualExpiry: input.warrantyExpiryDate,
    );

    await _db
        .into(_db.products)
        .insert(
          ProductsCompanion.insert(
            id: id,
            name: input.name.trim(),
            categoryId: input.categoryId,
            brand: Value(input.brand),
            model: Value(input.model),
            serialNumber: Value(input.serialNumber),
            purchaseDate: input.purchaseDate.toIso8601String(),
            purchasePriceMinor: Value(input.purchasePriceMinor),
            currencyCode: Value(input.currencyCode),
            sellerName: Value(input.sellerName),
            sellerPhone: Value(input.sellerPhone),
            sellerAddress: Value(input.sellerAddress),
            warrantyMode: input.warrantyMode.name,
            warrantyDurationValue: Value(input.warrantyDurationValue),
            warrantyDurationUnit: Value(input.warrantyDurationUnit?.name),
            warrantyExpiryDate: Value(expiryIso),
            warrantyNotes: Value(input.warrantyNotes),
            notes: Value(input.notes),
            reminderEnabled: Value(input.reminderEnabled),
            reminderOffsetsJson: Value(
              encodeReminderOffsets(input.reminderOffsetsDays),
            ),
            createdAt: now,
            updatedAt: now,
          ),
        );

    final created = await getProduct(id);
    return created!;
  }

  @override
  Future<Product?> getProduct(
    String id, {
    bool includeAttachments = true,
  }) async {
    final row = await (_db.select(
      _db.products,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;

    final attachments = includeAttachments
        ? await listAttachments(id)
        : const <Attachment>[];
    return mapProductRow(row, attachments: attachments);
  }

  @override
  Future<List<Product>> listProducts({
    ProductSort sort = ProductSort.updatedAtDesc,
    String? categoryId,
    String? searchQuery,
    bool includeAttachments = false,
    bool archivedOnly = false,
  }) async {
    final query = _db.select(_db.products);

    if (archivedOnly) {
      query.where((t) => t.archivedAt.isNotNull());
    } else {
      query.where((t) => t.archivedAt.isNull());
    }

    if (categoryId != null) {
      query.where((t) => t.categoryId.equals(categoryId));
    }

    if (archivedOnly) {
      query.orderBy([(t) => OrderingTerm.desc(t.archivedAt)]);
    } else {
      switch (sort) {
        case ProductSort.updatedAtDesc:
          query.orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
        case ProductSort.nameAsc:
          query.orderBy([(t) => OrderingTerm.asc(t.name)]);
        case ProductSort.purchaseDateDesc:
          query.orderBy([(t) => OrderingTerm.desc(t.purchaseDate)]);
        case ProductSort.expiryDateAsc:
          query.orderBy([(t) => OrderingTerm.asc(t.warrantyExpiryDate)]);
      }
    }

    final rows = await query.get();
    var products = <Product>[];
    for (final row in rows) {
      final attachments = includeAttachments
          ? await listAttachments(row.id)
          : const <Attachment>[];
      products.add(mapProductRow(row, attachments: attachments));
    }

    final trimmed = searchQuery?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      final needle = trimmed.toLowerCase();
      products = products
          .where(
            (p) =>
                p.name.toLowerCase().contains(needle) ||
                (p.brand?.toLowerCase().contains(needle) ?? false) ||
                (p.model?.toLowerCase().contains(needle) ?? false) ||
                (p.sellerName?.toLowerCase().contains(needle) ?? false),
          )
          .toList(growable: false);
    }

    return products;
  }

  @override
  Future<Product> updateProduct(Product product) async {
    _validateProduct(product);

    final now = DateTime.now().toUtc();
    final expiryIso = expiryIsoForStorage(
      mode: product.warrantyMode,
      purchaseDate: product.purchaseDate,
      durationValue: product.warrantyDurationValue,
      durationUnit: product.warrantyDurationUnit,
      manualExpiry: product.warrantyExpiryDate,
    );

    final updated =
        await (_db.update(
          _db.products,
        )..where((t) => t.id.equals(product.id))).write(
          ProductsCompanion(
            name: Value(product.name.trim()),
            categoryId: Value(product.categoryId),
            brand: Value(product.brand),
            model: Value(product.model),
            serialNumber: Value(product.serialNumber),
            purchaseDate: Value(product.purchaseDate.toIso8601String()),
            purchasePriceMinor: Value(product.purchasePriceMinor),
            currencyCode: Value(product.currencyCode),
            sellerName: Value(product.sellerName),
            sellerPhone: Value(product.sellerPhone),
            sellerAddress: Value(product.sellerAddress),
            warrantyMode: Value(product.warrantyMode.name),
            warrantyDurationValue: Value(product.warrantyDurationValue),
            warrantyDurationUnit: Value(product.warrantyDurationUnit?.name),
            warrantyExpiryDate: Value(expiryIso),
            warrantyNotes: Value(product.warrantyNotes),
            notes: Value(product.notes),
            reminderEnabled: Value(product.reminderEnabled),
            reminderOffsetsJson: Value(
              encodeReminderOffsets(product.reminderOffsetsDays),
            ),
            updatedAt: Value(now),
          ),
        );

    if (updated == 0) {
      throw StateError('Product not found: ${product.id}');
    }

    final reloaded = await getProduct(product.id);
    return reloaded!;
  }

  @override
  Future<void> archiveProduct(String id) async {
    final existing = await getProduct(id, includeAttachments: false);
    if (existing == null) {
      throw StateError('Product not found: $id');
    }
    if (existing.isArchived) return;

    final now = DateTime.now().toUtc();
    final updated =
        await (_db.update(_db.products)..where((t) => t.id.equals(id))).write(
          ProductsCompanion(
            archivedAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    if (updated == 0) {
      throw StateError('Product not found: $id');
    }
  }

  @override
  Future<void> restoreProduct(String id) async {
    final existing = await getProduct(id, includeAttachments: false);
    if (existing == null) {
      throw StateError('Product not found: $id');
    }
    if (!existing.isArchived) return;

    final now = DateTime.now().toUtc();
    final updated =
        await (_db.update(_db.products)..where((t) => t.id.equals(id))).write(
          ProductsCompanion(
            archivedAt: const Value(null),
            updatedAt: Value(now),
          ),
        );
    if (updated == 0) {
      throw StateError('Product not found: $id');
    }
  }

  @override
  Future<List<String>> permanentlyDeleteProduct(String id) {
    return _db.transaction(() async {
      final existing = await getProduct(id, includeAttachments: false);
      if (existing == null) {
        throw StateError('Product not found: $id');
      }

      final attachmentRows = await (_db.select(
        _db.attachments,
      )..where((t) => t.productId.equals(id))).get();
      final paths = attachmentRows
          .map((r) => r.relativePath)
          .toList(growable: false);

      await (_db.delete(
        _db.attachments,
      )..where((t) => t.productId.equals(id))).go();
      await (_db.delete(_db.products)..where((t) => t.id.equals(id))).go();

      return paths;
    });
  }

  @override
  Future<Attachment> addAttachment(
    String productId,
    NewAttachment input,
  ) async {
    final product = await getProduct(productId, includeAttachments: false);
    if (product == null) {
      throw StateError('Product not found: $productId');
    }

    final id = input.id ?? _uuid.v4();
    final now = DateTime.now().toUtc();

    await _db
        .into(_db.attachments)
        .insert(
          AttachmentsCompanion.insert(
            id: id,
            productId: productId,
            kind: input.kind.name,
            relativePath: input.relativePath,
            mimeType: input.mimeType,
            fileSizeBytes: input.fileSizeBytes,
            displayName: Value(input.displayName),
            createdAt: now,
          ),
        );

    await (_db.update(_db.products)..where((t) => t.id.equals(productId)))
        .write(ProductsCompanion(updatedAt: Value(now)));

    final rows = await (_db.select(
      _db.attachments,
    )..where((t) => t.id.equals(id))).getSingle();
    return mapAttachmentRow(rows);
  }

  @override
  Future<List<String>> removeAttachment(String attachmentId) async {
    final row = await (_db.select(
      _db.attachments,
    )..where((t) => t.id.equals(attachmentId))).getSingleOrNull();
    if (row == null) {
      throw StateError('Attachment not found: $attachmentId');
    }

    await (_db.delete(
      _db.attachments,
    )..where((t) => t.id.equals(attachmentId))).go();

    await (_db.update(_db.products)..where((t) => t.id.equals(row.productId)))
        .write(ProductsCompanion(updatedAt: Value(DateTime.now().toUtc())));

    return [row.relativePath];
  }

  @override
  Future<List<Attachment>> listAttachments(String productId) async {
    final rows =
        await (_db.select(_db.attachments)
              ..where((t) => t.productId.equals(productId))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();
    return rows.map(mapAttachmentRow).toList(growable: false);
  }

  void _validateNew(NewProduct input) {
    final result = WarrantyValidator.validate(
      WarrantyInput(
        productName: input.name,
        purchaseDate: input.purchaseDate,
        mode: input.warrantyMode,
        durationValue: input.warrantyDurationValue,
        durationUnit: input.warrantyDurationUnit,
        manualExpiryDate: input.warrantyExpiryDate,
      ),
    );
    if (!result.isValid) {
      throw ArgumentError('Invalid product: ${result.errors.join(', ')}');
    }
  }

  void _validateProduct(Product product) {
    final result = WarrantyValidator.validate(
      WarrantyInput(
        productName: product.name,
        purchaseDate: product.purchaseDate,
        mode: product.warrantyMode,
        durationValue: product.warrantyDurationValue,
        durationUnit: product.warrantyDurationUnit,
        manualExpiryDate: product.warrantyExpiryDate,
      ),
    );
    if (!result.isValid) {
      throw ArgumentError('Invalid product: ${result.errors.join(', ')}');
    }
  }
}
