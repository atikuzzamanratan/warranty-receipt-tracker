import 'package:drift/drift.dart';

import 'categories_table.dart';

/// Structured product records. Dates are stored as ISO `YYYY-MM-DD` text.
@DataClassName('ProductRow')
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get categoryId =>
      text().references(Categories, #id, onDelete: KeyAction.restrict)();
  TextColumn get brand => text().nullable()();
  TextColumn get model => text().nullable()();
  TextColumn get serialNumber => text().nullable()();
  TextColumn get purchaseDate => text()();
  IntColumn get purchasePriceMinor => integer().nullable()();
  TextColumn get currencyCode => text().nullable()();
  TextColumn get sellerName => text().nullable()();
  TextColumn get sellerPhone => text().nullable()();
  TextColumn get sellerAddress => text().nullable()();
  TextColumn get warrantyMode => text()();
  IntColumn get warrantyDurationValue => integer().nullable()();
  TextColumn get warrantyDurationUnit => text().nullable()();
  TextColumn get warrantyExpiryDate => text().nullable()();
  TextColumn get warrantyNotes => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get reminderOffsetsJson =>
      text().withDefault(const Constant('[30,7,1]'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  /// Soft-delete timestamp. Null means the item is active in My stuff.
  DateTimeColumn get archivedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
