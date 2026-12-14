import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:warranty_keeper/core/database/app_database.dart';
import 'package:warranty_keeper/core/database/built_in_categories.dart';
import 'package:warranty_keeper/features/products/data/drift_product_repository.dart';
import 'package:warranty_keeper/features/products/domain/product.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_mode.dart';

void main() {
  test('migrates v1 app_meta to v2 without losing meta rows', () async {
    final sqlite = sqlite3.openInMemory();
    sqlite.execute('''
      CREATE TABLE app_meta (
        key TEXT NOT NULL PRIMARY KEY,
        "value" TEXT NOT NULL
      );
    ''');
    sqlite.execute(
      "INSERT INTO app_meta (key, value) VALUES "
      "('schema_initialized_at', '2024-01-01T00:00:00.000Z'),"
      "('user_note', 'keep-me');",
    );
    sqlite.execute('PRAGMA user_version = 1;');

    final database = AppDatabase(NativeDatabase.opened(sqlite));

    expect(await database.readMeta('user_note'), 'keep-me');
    expect(await database.readMeta('schema_initialized_at'), isNotNull);
    expect(await database.readMeta('migrated_to_v2_at'), isNotNull);
    expect(await database.readMeta('migrated_to_v3_at'), isNotNull);

    final categories = await database.select(database.categories).get();
    expect(categories, hasLength(BuiltInCategoryIds.all.length));

    final repo = DriftProductRepository(database);
    final created = await repo.createProduct(
      const NewProduct(
        name: 'Post-migration item',
        categoryId: BuiltInCategoryIds.other,
        purchaseDate: CalendarDate(2024, 6, 1),
        warrantyMode: WarrantyMode.unknown,
      ),
    );
    expect(created.name, 'Post-migration item');
    expect(created.isArchived, isFalse);

    await repo.archiveProduct(created.id);
    expect((await repo.getProduct(created.id))?.isArchived, isTrue);

    await database.close();
  });
}
