import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'built_in_categories.dart';
import 'tables/app_meta_table.dart';
import 'tables/attachments_table.dart';
import 'tables/categories_table.dart';
import 'tables/products_table.dart';

part 'app_database.g.dart';

/// Schema version history:
/// - 1: Foundation stub (`app_meta` only).
/// - 2: Categories, products, attachments + built-in category seed.
/// - 3: Soft-delete archive (`products.archived_at`).
const int kAppDatabaseSchemaVersion = 3;

@DriftDatabase(tables: [AppMeta, Categories, Products, Attachments])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// In-memory database for unit/widget tests.
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => kAppDatabaseSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _seedMeta();
      await seedBuiltInCategories(this);
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(categories);
        await m.createTable(products);
        await m.createTable(attachments);
        await seedBuiltInCategories(this);
        await writeMeta(
          'migrated_to_v2_at',
          DateTime.now().toUtc().toIso8601String(),
        );
      }
      if (from < 3) {
        // Fresh v2→v3 installs need the column; v1→v3 createTable already
        // includes archivedAt from the current table definition.
        if (from >= 2) {
          await m.addColumn(products, products.archivedAt);
        }
        await writeMeta(
          'migrated_to_v3_at',
          DateTime.now().toUtc().toIso8601String(),
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _seedMeta() async {
    await into(appMeta).insert(
      AppMetaCompanion.insert(
        key: 'schema_initialized_at',
        value: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Future<String?> readMeta(String key) async {
    final row = await (select(
      appMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeMeta(String key, String value) {
    return into(
      appMeta,
    ).insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(
    name: 'warranty_keeper',
    native: const DriftNativeOptions(
      databaseDirectory: getApplicationDocumentsDirectory,
    ),
  );
}
