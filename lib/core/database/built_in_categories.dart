import 'package:drift/drift.dart';

import 'app_database.dart';

/// Stable built-in category IDs (localize via [nameKey] in the UI layer).
abstract final class BuiltInCategoryIds {
  static const mobilePhones = 'mobile_phones';
  static const computersLaptops = 'computers_laptops';
  static const tvsEntertainment = 'tvs_entertainment';
  static const homeAppliances = 'home_appliances';
  static const kitchenAppliances = 'kitchen_appliances';
  static const furniture = 'furniture';
  static const vehiclesAccessories = 'vehicles_accessories';
  static const toolsEquipment = 'tools_equipment';
  static const fashionAccessories = 'fashion_accessories';
  static const other = 'other';

  static const all = <String>[
    mobilePhones,
    computersLaptops,
    tvsEntertainment,
    homeAppliances,
    kitchenAppliances,
    furniture,
    vehiclesAccessories,
    toolsEquipment,
    fashionAccessories,
    other,
  ];
}

/// Localization ARB keys for built-in categories (wired in a later UI phase).
abstract final class BuiltInCategoryNameKeys {
  static const map = <String, String>{
    BuiltInCategoryIds.mobilePhones: 'categoryMobilePhones',
    BuiltInCategoryIds.computersLaptops: 'categoryComputersLaptops',
    BuiltInCategoryIds.tvsEntertainment: 'categoryTvsEntertainment',
    BuiltInCategoryIds.homeAppliances: 'categoryHomeAppliances',
    BuiltInCategoryIds.kitchenAppliances: 'categoryKitchenAppliances',
    BuiltInCategoryIds.furniture: 'categoryFurniture',
    BuiltInCategoryIds.vehiclesAccessories: 'categoryVehiclesAccessories',
    BuiltInCategoryIds.toolsEquipment: 'categoryToolsEquipment',
    BuiltInCategoryIds.fashionAccessories: 'categoryFashionAccessories',
    BuiltInCategoryIds.other: 'categoryOther',
  };
}

Future<void> seedBuiltInCategories(AppDatabase db) async {
  final now = DateTime.now().toUtc();
  for (var i = 0; i < BuiltInCategoryIds.all.length; i++) {
    final id = BuiltInCategoryIds.all[i];
    await db
        .into(db.categories)
        .insertOnConflictUpdate(
          CategoriesCompanion.insert(
            id: id,
            nameKey: BuiltInCategoryNameKeys.map[id]!,
            isBuiltIn: const Value(true),
            sortOrder: i,
            createdAt: now,
          ),
        );
  }
}
