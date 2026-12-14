import 'package:flutter_test/flutter_test.dart';
import 'package:warranty_keeper/core/notifications/reminder_planner.dart';
import 'package:warranty_keeper/features/products/domain/product.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_mode.dart';

void main() {
  const today = CalendarDate(2026, 6, 1);
  final now = DateTime(2026, 6, 1, 8);

  ({String title, String body}) copy({
    required String productName,
    required int daysBeforeExpiry,
  }) {
    return (
      title: 'Warranty ending soon',
      body: '$productName in $daysBeforeExpiry days',
    );
  }

  Product product({
    required String id,
    required String name,
    required CalendarDate expiry,
    bool reminderEnabled = true,
    List<int> offsets = const [30, 7, 1],
    WarrantyMode mode = WarrantyMode.manualExpiry,
  }) {
    return Product(
      id: id,
      name: name,
      categoryId: 'cat',
      purchaseDate: CalendarDate(2025, 1, 1),
      warrantyMode: mode,
      warrantyExpiryDate: expiry,
      reminderEnabled: reminderEnabled,
      reminderOffsetsDays: offsets,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('plans future offsets only, sorted by fire time', () {
    final planned = ReminderPlanner.plan(
      products: [
        product(id: 'p1', name: 'Phone', expiry: CalendarDate(2026, 6, 20)),
      ],
      today: today,
      copyBuilder: copy,
      clock: () => now,
    );

    expect(planned.map((r) => r.daysBeforeExpiry), [7, 1]);
    expect(planned.every((r) => r.productName == 'Phone'), isTrue);
    expect(planned.first.fireAt, DateTime(2026, 6, 13, 9));
    expect(planned.last.fireAt, DateTime(2026, 6, 19, 9));
  });

  test('skips disabled, none, unknown, and past fire times', () {
    final planned = ReminderPlanner.plan(
      products: [
        product(
          id: 'off',
          name: 'Off',
          expiry: CalendarDate(2026, 7, 1),
          reminderEnabled: false,
        ),
        product(
          id: 'none',
          name: 'None',
          expiry: CalendarDate(2026, 7, 1),
          mode: WarrantyMode.none,
        ),
        product(
          id: 'past',
          name: 'Past',
          expiry: CalendarDate(2026, 6, 2),
          offsets: const [1],
        ),
      ],
      today: today,
      copyBuilder: copy,
      clock: () => DateTime(2026, 6, 1, 10),
    );

    expect(planned, isEmpty);
  });

  test('includes same-day offset when fire time is still ahead', () {
    final planned = ReminderPlanner.plan(
      products: [
        product(
          id: 'today',
          name: 'Fan',
          expiry: CalendarDate(2026, 6, 1),
          offsets: const [0],
        ),
      ],
      today: today,
      copyBuilder: copy,
      clock: () => DateTime(2026, 6, 1, 8),
    );

    expect(planned, hasLength(1));
    expect(planned.single.daysBeforeExpiry, 0);
    expect(planned.single.title, 'Warranty ending soon');
    expect(planned.single.body, 'Fan in 0 days');
  });
}
