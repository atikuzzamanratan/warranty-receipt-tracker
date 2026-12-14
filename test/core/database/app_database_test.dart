import 'package:flutter_test/flutter_test.dart';
import 'package:warranty_keeper/core/database/app_database.dart';
import 'package:warranty_keeper/core/database/built_in_categories.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.memory();
  });

  tearDown(() async {
    await database.close();
  });

  test('schema version is 3 for archive soft-delete', () {
    expect(database.schemaVersion, kAppDatabaseSchemaVersion);
    expect(kAppDatabaseSchemaVersion, 3);
  });

  test('onCreate seeds meta and built-in categories', () async {
    final initializedAt = await database.readMeta('schema_initialized_at');
    expect(initializedAt, isNotNull);

    final categories = await database.select(database.categories).get();
    expect(categories, hasLength(BuiltInCategoryIds.all.length));
    expect(categories.map((c) => c.id), containsAll(BuiltInCategoryIds.all));
  });

  test('meta read/write still works', () async {
    await database.writeMeta('foundation_phase', '3');
    expect(await database.readMeta('foundation_phase'), '3');
  });
}
