import 'package:drift/drift.dart';

/// Key-value meta used for schema bookkeeping and lightweight flags.
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
