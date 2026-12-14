import '../../warranties/domain/calendar_date.dart';
import '../../warranties/domain/warranty_duration_unit.dart';
import '../../warranties/domain/warranty_mode.dart';
import 'attachment.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.purchaseDate,
    required this.warrantyMode,
    required this.reminderEnabled,
    required this.reminderOffsetsDays,
    required this.createdAt,
    required this.updatedAt,
    this.brand,
    this.model,
    this.serialNumber,
    this.purchasePriceMinor,
    this.currencyCode,
    this.sellerName,
    this.sellerPhone,
    this.sellerAddress,
    this.warrantyDurationValue,
    this.warrantyDurationUnit,
    this.warrantyExpiryDate,
    this.warrantyNotes,
    this.notes,
    this.archivedAt,
    this.attachments = const [],
  });

  final String id;
  final String name;
  final String categoryId;
  final String? brand;
  final String? model;
  final String? serialNumber;
  final CalendarDate purchaseDate;
  final int? purchasePriceMinor;
  final String? currencyCode;
  final String? sellerName;
  final String? sellerPhone;
  final String? sellerAddress;
  final WarrantyMode warrantyMode;
  final int? warrantyDurationValue;
  final WarrantyDurationUnit? warrantyDurationUnit;
  final CalendarDate? warrantyExpiryDate;
  final String? warrantyNotes;
  final String? notes;
  final bool reminderEnabled;
  final List<int> reminderOffsetsDays;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? archivedAt;
  final List<Attachment> attachments;

  bool get isArchived => archivedAt != null;

  Product copyWith({
    String? name,
    String? categoryId,
    String? brand,
    String? model,
    String? serialNumber,
    CalendarDate? purchaseDate,
    int? purchasePriceMinor,
    String? currencyCode,
    String? sellerName,
    String? sellerPhone,
    String? sellerAddress,
    WarrantyMode? warrantyMode,
    int? warrantyDurationValue,
    WarrantyDurationUnit? warrantyDurationUnit,
    CalendarDate? warrantyExpiryDate,
    String? warrantyNotes,
    String? notes,
    bool? reminderEnabled,
    List<int>? reminderOffsetsDays,
    List<Attachment>? attachments,
    DateTime? updatedAt,
    DateTime? archivedAt,
    bool clearBrand = false,
    bool clearModel = false,
    bool clearSerialNumber = false,
    bool clearPurchasePrice = false,
    bool clearCurrencyCode = false,
    bool clearSellerName = false,
    bool clearSellerPhone = false,
    bool clearSellerAddress = false,
    bool clearWarrantyDuration = false,
    bool clearWarrantyExpiryDate = false,
    bool clearWarrantyNotes = false,
    bool clearNotes = false,
    bool clearArchivedAt = false,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      brand: clearBrand ? null : (brand ?? this.brand),
      model: clearModel ? null : (model ?? this.model),
      serialNumber: clearSerialNumber
          ? null
          : (serialNumber ?? this.serialNumber),
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePriceMinor: clearPurchasePrice
          ? null
          : (purchasePriceMinor ?? this.purchasePriceMinor),
      currencyCode: clearCurrencyCode
          ? null
          : (currencyCode ?? this.currencyCode),
      sellerName: clearSellerName ? null : (sellerName ?? this.sellerName),
      sellerPhone: clearSellerPhone ? null : (sellerPhone ?? this.sellerPhone),
      sellerAddress: clearSellerAddress
          ? null
          : (sellerAddress ?? this.sellerAddress),
      warrantyMode: warrantyMode ?? this.warrantyMode,
      warrantyDurationValue: clearWarrantyDuration
          ? null
          : (warrantyDurationValue ?? this.warrantyDurationValue),
      warrantyDurationUnit: clearWarrantyDuration
          ? null
          : (warrantyDurationUnit ?? this.warrantyDurationUnit),
      warrantyExpiryDate: clearWarrantyExpiryDate
          ? null
          : (warrantyExpiryDate ?? this.warrantyExpiryDate),
      warrantyNotes: clearWarrantyNotes
          ? null
          : (warrantyNotes ?? this.warrantyNotes),
      notes: clearNotes ? null : (notes ?? this.notes),
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderOffsetsDays: reminderOffsetsDays ?? this.reminderOffsetsDays,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: clearArchivedAt ? null : (archivedAt ?? this.archivedAt),
      attachments: attachments ?? this.attachments,
    );
  }
}

/// Fields required to create a product (ID assigned by repository unless provided).
class NewProduct {
  const NewProduct({
    required this.name,
    required this.categoryId,
    required this.purchaseDate,
    required this.warrantyMode,
    this.id,
    this.brand,
    this.model,
    this.serialNumber,
    this.purchasePriceMinor,
    this.currencyCode,
    this.sellerName,
    this.sellerPhone,
    this.sellerAddress,
    this.warrantyDurationValue,
    this.warrantyDurationUnit,
    this.warrantyExpiryDate,
    this.warrantyNotes,
    this.notes,
    this.reminderEnabled = true,
    this.reminderOffsetsDays = const [30, 7, 1],
  });

  final String? id;
  final String name;
  final String categoryId;
  final String? brand;
  final String? model;
  final String? serialNumber;
  final CalendarDate purchaseDate;
  final int? purchasePriceMinor;
  final String? currencyCode;
  final String? sellerName;
  final String? sellerPhone;
  final String? sellerAddress;
  final WarrantyMode warrantyMode;
  final int? warrantyDurationValue;
  final WarrantyDurationUnit? warrantyDurationUnit;
  final CalendarDate? warrantyExpiryDate;
  final String? warrantyNotes;
  final String? notes;
  final bool reminderEnabled;
  final List<int> reminderOffsetsDays;
}
