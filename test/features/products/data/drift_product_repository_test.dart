import 'package:flutter_test/flutter_test.dart';
import 'package:warranty_keeper/core/database/app_database.dart';
import 'package:warranty_keeper/core/database/built_in_categories.dart';
import 'package:warranty_keeper/features/products/data/drift_product_repository.dart';
import 'package:warranty_keeper/features/products/domain/attachment.dart';
import 'package:warranty_keeper/features/products/domain/attachment_kind.dart';
import 'package:warranty_keeper/features/products/domain/product.dart';
import 'package:warranty_keeper/features/products/domain/product_repository.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_duration_unit.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_mode.dart';

void main() {
  late AppDatabase database;
  late DriftProductRepository repository;

  setUp(() {
    database = AppDatabase.memory();
    repository = DriftProductRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  NewProduct phoneProduct({
    String name = 'Pixel Phone',
    String? brand = 'Google',
  }) {
    return NewProduct(
      name: name,
      categoryId: BuiltInCategoryIds.mobilePhones,
      purchaseDate: const CalendarDate(2024, 1, 31),
      warrantyMode: WarrantyMode.duration,
      warrantyDurationValue: 12,
      warrantyDurationUnit: WarrantyDurationUnit.months,
      brand: brand,
    );
  }

  test('lists seeded categories', () async {
    final categories = await repository.listCategories();
    expect(categories, isNotEmpty);
    expect(categories.first.isBuiltIn, isTrue);
  });

  test(
    'create, read, update, delete product; duration expiry clamped',
    () async {
      final created = await repository.createProduct(phoneProduct());
      expect(created.id, isNotEmpty);
      expect(created.warrantyExpiryDate, const CalendarDate(2025, 1, 31));

      final fetched = await repository.getProduct(created.id);
      expect(fetched?.name, 'Pixel Phone');
      expect(fetched?.warrantyExpiryDate, const CalendarDate(2025, 1, 31));

      final updated = await repository.updateProduct(
        created.copyWith(name: 'Pixel 8', brand: 'Google'),
      );
      expect(updated.name, 'Pixel 8');

      await repository.archiveProduct(created.id);
      final archived = await repository.getProduct(created.id);
      expect(archived?.isArchived, isTrue);
      expect(await repository.listProducts(), isEmpty);
      expect(
        await repository.listProducts(archivedOnly: true),
        hasLength(1),
      );

      await repository.restoreProduct(created.id);
      expect((await repository.getProduct(created.id))?.isArchived, isFalse);
      expect(await repository.listProducts(), hasLength(1));

      final paths = await repository.permanentlyDeleteProduct(created.id);
      expect(paths, isEmpty);
      expect(await repository.getProduct(created.id), isNull);
    },
  );

  test('records survive repository recreate on same database', () async {
    final created = await repository.createProduct(phoneProduct());
    final again = DriftProductRepository(database);
    final fetched = await again.getProduct(created.id);
    expect(fetched?.id, created.id);
    expect(fetched?.name, created.name);
  });

  test('search and category filter', () async {
    await repository.createProduct(
      phoneProduct(name: 'Alpha Phone', brand: 'Acme'),
    );
    await repository.createProduct(
      NewProduct(
        name: 'Oven',
        categoryId: BuiltInCategoryIds.kitchenAppliances,
        purchaseDate: const CalendarDate(2024, 5, 1),
        warrantyMode: WarrantyMode.none,
      ),
    );

    final phones = await repository.listProducts(
      categoryId: BuiltInCategoryIds.mobilePhones,
    );
    expect(phones, hasLength(1));
    expect(phones.single.name, 'Alpha Phone');

    final search = await repository.listProducts(searchQuery: 'acme');
    expect(search, hasLength(1));
  });

  test('attachments cascade on permanent delete and paths returned', () async {
    final product = await repository.createProduct(phoneProduct());
    final attachment = await repository.addAttachment(
      product.id,
      const NewAttachment(
        kind: AttachmentKind.receipt,
        relativePath: 'attachments/receipt-1.jpg',
        mimeType: 'image/jpeg',
        fileSizeBytes: 1200,
        displayName: 'Receipt',
      ),
    );
    expect(attachment.productId, product.id);

    final listed = await repository.listAttachments(product.id);
    expect(listed, hasLength(1));

    await repository.archiveProduct(product.id);
    expect(await repository.listAttachments(product.id), hasLength(1));

    final paths = await repository.permanentlyDeleteProduct(product.id);
    expect(paths, ['attachments/receipt-1.jpg']);
    expect(await repository.listAttachments(product.id), isEmpty);
  });

  test('manual expiry and none modes persist', () async {
    final manual = await repository.createProduct(
      const NewProduct(
        name: 'Manual Warranty Item',
        categoryId: BuiltInCategoryIds.other,
        purchaseDate: CalendarDate(2024, 3, 1),
        warrantyMode: WarrantyMode.manualExpiry,
        warrantyExpiryDate: CalendarDate(2026, 3, 1),
      ),
    );
    expect(manual.warrantyExpiryDate, const CalendarDate(2026, 3, 1));

    final none = await repository.createProduct(
      const NewProduct(
        name: 'No Warranty Item',
        categoryId: BuiltInCategoryIds.other,
        purchaseDate: CalendarDate(2024, 3, 1),
        warrantyMode: WarrantyMode.none,
      ),
    );
    expect(none.warrantyExpiryDate, isNull);
  });

  test('sort by name', () async {
    await repository.createProduct(phoneProduct(name: 'Bravo'));
    await repository.createProduct(phoneProduct(name: 'Alpha'));
    final listed = await repository.listProducts(sort: ProductSort.nameAsc);
    expect(listed.map((p) => p.name).toList(), ['Alpha', 'Bravo']);
  });
}
