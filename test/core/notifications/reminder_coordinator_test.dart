import 'package:flutter_test/flutter_test.dart';
import 'package:warranty_keeper/core/notifications/reminder_coordinator.dart';
import 'package:warranty_keeper/core/notifications/reminder_notification_port.dart';
import 'package:warranty_keeper/core/notifications/reminder_permission_status.dart';
import 'package:warranty_keeper/features/products/domain/product.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_mode.dart';

class FakeNotifications implements ReminderNotificationPort {
  ReminderPermissionStatus status = ReminderPermissionStatus.granted;
  final List<ScheduledReminder> scheduled = [];
  final List<int> cancelledIds = [];
  int cancelAllCount = 0;
  int initializeCount = 0;

  @override
  Future<void> initialize() async {
    initializeCount++;
  }

  @override
  Future<ReminderPermissionStatus> permissionStatus() async => status;

  @override
  Future<ReminderPermissionStatus> requestPermission() async {
    status = ReminderPermissionStatus.granted;
    return status;
  }

  @override
  Future<void> cancelIds(Iterable<int> ids) async {
    cancelledIds.addAll(ids);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    scheduled.clear();
  }

  @override
  Future<void> schedule(ScheduledReminder reminder) async {
    scheduled.add(reminder);
  }

  @override
  Future<void> replaceAll(List<ScheduledReminder> reminders) async {
    await cancelAll();
    scheduled.addAll(reminders);
  }
}

void main() {
  final now = DateTime(2026, 6, 1, 8);
  const today = CalendarDate(2026, 6, 1);

  ({String title, String body}) copy({
    required String productName,
    required int daysBeforeExpiry,
  }) {
    return (title: 'Title', body: '$productName:$daysBeforeExpiry');
  }

  Product makeProduct({
    String id = 'p1',
    bool reminderEnabled = true,
    CalendarDate? expiry,
  }) {
    return Product(
      id: id,
      name: 'Blender',
      categoryId: 'cat',
      purchaseDate: CalendarDate(2025, 1, 1),
      warrantyMode: WarrantyMode.manualExpiry,
      warrantyExpiryDate: expiry ?? CalendarDate(2026, 7, 1),
      reminderEnabled: reminderEnabled,
      reminderOffsetsDays: const [30, 7, 1],
      createdAt: now,
      updatedAt: now,
    );
  }

  test('syncProduct schedules when permission granted', () async {
    final fake = FakeNotifications();
    final coordinator = ReminderCoordinator(notifications: fake);

    await coordinator.syncProduct(
      makeProduct(),
      copyBuilder: copy,
      today: today,
      clock: () => now,
    );

    expect(fake.cancelledIds, isNotEmpty);
    expect(fake.scheduled.map((r) => r.daysBeforeExpiry), [30, 7, 1]);
  });

  test('syncProduct does not schedule when permission denied', () async {
    final fake = FakeNotifications()..status = ReminderPermissionStatus.denied;
    final coordinator = ReminderCoordinator(notifications: fake);

    await coordinator.syncProduct(
      makeProduct(),
      copyBuilder: copy,
      today: today,
      clock: () => now,
    );

    expect(fake.scheduled, isEmpty);
    expect(fake.cancelledIds, isNotEmpty);
  });

  test('syncProduct cancels only when reminders disabled', () async {
    final fake = FakeNotifications();
    final coordinator = ReminderCoordinator(notifications: fake);

    await coordinator.syncProduct(
      makeProduct(reminderEnabled: false),
      copyBuilder: copy,
      today: today,
      clock: () => now,
    );

    expect(fake.scheduled, isEmpty);
    expect(fake.cancelledIds, isNotEmpty);
  });

  test('reconcileAll replaces schedules when granted', () async {
    final fake = FakeNotifications();
    final coordinator = ReminderCoordinator(notifications: fake);

    await coordinator.reconcileAll(
      [makeProduct(id: 'a'), makeProduct(id: 'b')],
      copyBuilder: copy,
      today: today,
      clock: () => now,
    );

    expect(fake.cancelAllCount, 1);
    expect(fake.scheduled.length, 6);
  });

  test('reconcileAll cancels everything when permission denied', () async {
    final fake = FakeNotifications()..status = ReminderPermissionStatus.denied;
    final coordinator = ReminderCoordinator(notifications: fake);

    await coordinator.reconcileAll(
      [makeProduct()],
      copyBuilder: copy,
      today: today,
      clock: () => now,
    );

    expect(fake.cancelAllCount, 1);
    expect(fake.scheduled, isEmpty);
  });
}
