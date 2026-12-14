import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warranty_keeper/core/backup/backup_models.dart';
import 'package:warranty_keeper/core/backup/backup_service.dart';
import 'package:warranty_keeper/core/database/app_database.dart';
import 'package:warranty_keeper/core/database/built_in_categories.dart';
import 'package:warranty_keeper/core/files/attachment_store.dart';
import 'package:warranty_keeper/core/settings/app_settings_store.dart';
import 'package:warranty_keeper/features/products/application/products_controller.dart';
import 'package:warranty_keeper/features/products/data/drift_product_repository.dart';
import 'package:warranty_keeper/features/products/domain/attachment.dart';
import 'package:warranty_keeper/features/products/domain/attachment_kind.dart';
import 'package:warranty_keeper/features/products/domain/product.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_duration_unit.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_mode.dart';

class _FakePathProvider extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _FakePathProvider(this.root);

  final Directory root;

  @override
  Future<String?> getApplicationDocumentsPath() async => root.path;

  @override
  Future<String?> getTemporaryPath() async =>
      Directory(p.join(root.path, 'tmp')).path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late AppDatabase database;
  late DriftProductRepository repository;
  late ProductsController products;
  late AppSettingsStore settings;
  late BackupService backup;
  late PathProviderPlatform previous;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    previous = PathProviderPlatform.instance;
    tempRoot = await Directory.systemTemp.createTemp('wk_backup_test_');
    await Directory(p.join(tempRoot.path, 'tmp')).create(recursive: true);
    PathProviderPlatform.instance = _FakePathProvider(tempRoot);

    database = AppDatabase.memory();
    repository = DriftProductRepository(database);
    products = ProductsController(
      repository,
      attachmentStore: AttachmentStore(),
    );
    settings = AppSettingsStore(await SharedPreferences.getInstance());
    backup = BackupService(products: products, settings: settings);
  });

  tearDown(() async {
    PathProviderPlatform.instance = previous;
    await database.close();
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<Product> seedPhone() {
    return repository.createProduct(
      const NewProduct(
        name: 'Backup Phone',
        categoryId: BuiltInCategoryIds.mobilePhones,
        purchaseDate: CalendarDate(2024, 1, 15),
        warrantyMode: WarrantyMode.duration,
        warrantyDurationValue: 12,
        warrantyDurationUnit: WarrantyDurationUnit.months,
        brand: 'TestBrand',
      ),
    );
  }

  test('export then merge restore round-trips product fields', () async {
    final created = await seedPhone();
    final file = await backup.exportToTempFile();
    expect(await file.exists(), isTrue);
    expect(file.path.endsWith('.wkbackup'), isTrue);

    await repository.permanentlyDeleteProduct(created.id);
    expect(await repository.listProducts(), isEmpty);

    final result = await backup.restoreFromFile(
      path: file.path,
      mode: BackupRestoreMode.merge,
    );
    expect(result.importedProducts, 1);

    final restored = await repository.getProduct(created.id);
    expect(restored?.name, 'Backup Phone');
    expect(restored?.brand, 'TestBrand');
    expect(restored?.warrantyDurationValue, 12);
  });

  test('replace mode clears existing then imports', () async {
    await seedPhone();
    await repository.createProduct(
      const NewProduct(
        name: 'Other Item',
        categoryId: BuiltInCategoryIds.other,
        purchaseDate: CalendarDate(2024, 2, 1),
        warrantyMode: WarrantyMode.unknown,
      ),
    );
    expect(await repository.listProducts(), hasLength(2));

    final file = await backup.exportToTempFile();

    await repository.createProduct(
      const NewProduct(
        name: 'Should Be Removed',
        categoryId: BuiltInCategoryIds.furniture,
        purchaseDate: CalendarDate(2024, 3, 1),
        warrantyMode: WarrantyMode.none,
      ),
    );

    final result = await backup.restoreFromFile(
      path: file.path,
      mode: BackupRestoreMode.replace,
    );
    expect(result.importedProducts, 2);
    final names = (await repository.listProducts()).map((p) => p.name).toSet();
    expect(names, {'Backup Phone', 'Other Item'});
    expect(names.contains('Should Be Removed'), isFalse);
  });

  test('rejects corrupt zip', () async {
    final bad = File(p.join(tempRoot.path, 'bad.wkbackup'));
    await bad.writeAsString('not-a-zip');
    expect(
      () => backup.restoreFromFile(
        path: bad.path,
        mode: BackupRestoreMode.merge,
      ),
      throwsA(
        isA<BackupException>().having(
          (e) => e.code,
          'code',
          BackupErrorCode.corrupt,
        ),
      ),
    );
  });

  test('exports attachment bytes when file exists', () async {
    final created = await seedPhone();
    final store = products.attachmentStore;
    final relative = p
        .join('attachments', created.id, 'att-1.jpg')
        .replaceAll('\\', '/');
    await store.writeRelativeBytes(
      relativePath: relative,
      bytes: List<int>.generate(64, (i) => i),
    );
    await repository.addAttachment(
      created.id,
      NewAttachment(
        id: 'att-1',
        kind: AttachmentKind.receipt,
        relativePath: relative,
        mimeType: 'image/jpeg',
        fileSizeBytes: 64,
        displayName: 'Receipt',
      ),
    );

    final file = await backup.exportToTempFile();
    await repository.permanentlyDeleteProduct(created.id);
    await store.deleteRelativePaths([relative]);

    final result = await backup.restoreFromFile(
      path: file.path,
      mode: BackupRestoreMode.replace,
    );
    expect(result.importedProducts, 1);
    expect(result.restoredAttachments, 1);
    final product = await repository.getProduct(created.id);
    expect(product?.attachments, hasLength(1));
    final restoredFile = await store.resolveFile(
      product!.attachments.first.relativePath,
    );
    expect(await restoredFile.exists(), isTrue);
    expect(await restoredFile.length(), 64);
  });
}
