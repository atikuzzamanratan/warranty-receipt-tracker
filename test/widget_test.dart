import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warranty_keeper/app/app.dart';
import 'package:warranty_keeper/core/database/app_database.dart';
import 'package:warranty_keeper/core/database/built_in_categories.dart';
import 'package:warranty_keeper/core/settings/app_settings_store.dart';
import 'package:warranty_keeper/features/products/application/products_controller.dart';
import 'package:warranty_keeper/features/products/data/drift_product_repository.dart';
import 'package:warranty_keeper/features/products/domain/product.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_mode.dart';
import 'package:warranty_keeper/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late AppSettingsStore settings;
  late ProductsController products;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = AppDatabase.memory();
    settings = await AppSettingsStore.create();
    products = ProductsController(DriftProductRepository(database));
  });

  tearDown(() async {
    products.dispose();
    await database.close();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      WarrantyKeeperApp(
        database: database,
        settings: settings,
        products: products,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('app loads home shell with friendly English labels', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Warranty Keeper'), findsWidgets);
    expect(find.text('My stuff'), findsOneWidget);
    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('empty dashboard shows guidance and add action', (tester) async {
    await pumpApp(tester);

    expect(find.text('Nothing saved yet'), findsOneWidget);
    expect(find.text('Add item'), findsWidgets);
  });

  testWidgets('populated dashboard shows summary counts', (tester) async {
    final today = CalendarDate.today();
    await products.createProduct(
      NewProduct(
        name: 'Test Phone',
        categoryId: BuiltInCategoryIds.mobilePhones,
        purchaseDate: today.addDays(-335),
        warrantyMode: WarrantyMode.manualExpiry,
        warrantyExpiryDate: today.addDays(20),
      ),
    );

    await pumpApp(tester);

    expect(find.text('All items'), findsOneWidget);
    expect(find.text('Test Phone'), findsOneWidget);
  });

  testWidgets('Bangla locale shows Banglish navigation labels', (tester) async {
    await settings.setLocaleOverride(const Locale('bn'));
    await pumpApp(tester);

    expect(find.text('Warranty Keeper'), findsWidgets);
    expect(find.text('হোম'), findsOneWidget);
    expect(find.text('আমার জিনিস'), findsOneWidget);
    expect(find.text('রিমাইন্ডার'), findsOneWidget);
    expect(find.text('সেটিংস'), findsOneWidget);
  });

  testWidgets('supported locales include English and Bangla', (tester) async {
    expect(
      AppLocalizations.supportedLocales,
      containsAll([const Locale('en'), const Locale('bn')]),
    );
  });

  testWidgets('reminders tab shows upcoming empty state', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No upcoming reminders. Turn reminders on for an item to see them here.',
      ),
      findsOneWidget,
    );
    expect(find.text('Coming up'), findsOneWidget);
  });

  testWidgets('settings tab shows language theme and about links', (
    tester,
  ) async {
    final view = tester.view;
    view.physicalSize = const Size(800, 2000);
    view.devicePixelRatio = 1.0;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    await pumpApp(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Default currency'), findsOneWidget);
    expect(find.text('Pro'), findsOneWidget);
    expect(find.text('Get Pro'), findsOneWidget);
    expect(find.text('Restore purchase'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('About Warranty Keeper'), findsOneWidget);

    await tester.tap(find.text('Privacy'));
    await tester.pumpAndSettle();
    expect(find.textContaining('on this phone only'), findsOneWidget);
  });

  testWidgets('add item form validates blank name', (tester) async {
    final view = tester.view;
    view.physicalSize = const Size(800, 2000);
    view.devicePixelRatio = 1.0;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    await pumpApp(tester);
    await tester.tap(find.text('Add item').first);
    await tester.pumpAndSettle();

    expect(find.text('About the item'), findsOneWidget);

    final saveButton = find.widgetWithText(FilledButton, 'Save');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Please type an item name.'), findsWidgets);
  });
}
