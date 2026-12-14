import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/app_info.dart';
import '../../../app/app_scope.dart';
import '../../../app/router/app_router.dart';
import '../../../core/database/built_in_categories.dart';
import '../../../core/monetization/free_tier_limit_exception.dart';
import '../../../core/ui/screen_insets.dart';
import '../../../l10n/app_localizations.dart';
import '../../monetization/presentation/pro_upgrade_sheet.dart';
import '../../warranties/domain/calendar_date.dart';
import '../../warranties/domain/reminder_schedule.dart';
import '../../warranties/domain/warranty_calculator.dart';
import '../../warranties/domain/warranty_duration_unit.dart';
import '../../warranties/domain/warranty_input.dart';
import '../../warranties/domain/warranty_mode.dart';
import '../../warranties/domain/warranty_validator.dart';
import '../application/products_controller.dart';
import '../domain/category.dart';
import '../domain/product.dart';
import 'attachment_section.dart';
import 'category_icons.dart';
import 'product_l10n.dart';
import 'product_photos_section.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({this.productId, super.key});

  final String? productId;

  bool get isEditing => productId != null;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _serialController = TextEditingController();
  final _priceController = TextEditingController();
  final _currencyController = TextEditingController();
  final _sellerNameController = TextEditingController();
  final _sellerPhoneController = TextEditingController();
  final _sellerAddressController = TextEditingController();
  final _durationController = TextEditingController(text: '12');
  final _warrantyNotesController = TextEditingController();
  final _notesController = TextEditingController();

  List<ProductCategory> _categories = const [];
  String _categoryId = BuiltInCategoryIds.other;
  CalendarDate _purchaseDate = CalendarDate.today();
  CalendarDate? _manualExpiry;
  WarrantyMode _mode = WarrantyMode.duration;
  WarrantyDurationUnit _durationUnit = WarrantyDurationUnit.months;
  bool _reminderEnabled = true;
  List<int> _reminderOffsetsDays = List<int>.from(
    ReminderSchedule.defaultOffsetsDays,
  );
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  Product? _existing;
  String? _loadError;
  ProductsController? _products;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final products = AppScope.of(context).products;
    if (!identical(_products, products)) {
      _products?.removeListener(_onProductsChanged);
      _products = products;
      _products!.addListener(_onProductsChanged);
    }
  }

  Future<void> _onProductsChanged() async {
    final id = widget.productId;
    if (!mounted || id == null) return;
    final updated = await _products?.getProduct(id);
    if (!mounted || updated == null) return;
    // Refresh attachments only — keep in-progress form edits.
    setState(() => _existing = updated);
  }

  Future<void> _bootstrap() async {
    try {
      final scope = AppScope.of(context);
      final products = scope.products;
      final settings = scope.settings;
      final categories = await products.listCategories();
      Product? existing;
      if (widget.productId != null) {
        existing = await products.getProduct(widget.productId!);
        if (existing == null) {
          setState(() {
            _loading = false;
            _loadError = 'missing';
          });
          return;
        }
        _applyExisting(existing);
      } else {
        _currencyController.text = settings.defaultCurrencyCode;
        _reminderOffsetsDays = List<int>.from(
          settings.defaultReminderOffsetsDays,
        );
        if (categories.isNotEmpty) {
          _categoryId = categories.first.id;
        }
      }
      setState(() {
        _categories = categories;
        _existing = existing;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _loadError = 'error';
      });
    }
  }

  void _applyExisting(Product product) {
    _nameController.text = product.name;
    _categoryId = product.categoryId;
    _brandController.text = product.brand ?? '';
    _modelController.text = product.model ?? '';
    _serialController.text = product.serialNumber ?? '';
    _purchaseDate = product.purchaseDate;
    if (product.purchasePriceMinor != null) {
      _priceController.text = (product.purchasePriceMinor! / 100)
          .toStringAsFixed(2);
    }
    _currencyController.text =
        product.currencyCode ??
        AppScope.of(context).settings.defaultCurrencyCode;
    _sellerNameController.text = product.sellerName ?? '';
    _sellerPhoneController.text = product.sellerPhone ?? '';
    _sellerAddressController.text = product.sellerAddress ?? '';
    _mode = product.warrantyMode;
    _durationController.text = (product.warrantyDurationValue ?? 12).toString();
    _durationUnit = product.warrantyDurationUnit ?? WarrantyDurationUnit.months;
    _manualExpiry = product.warrantyMode == WarrantyMode.manualExpiry
        ? product.warrantyExpiryDate
        : null;
    _warrantyNotesController.text = product.warrantyNotes ?? '';
    _notesController.text = product.notes ?? '';
    _reminderEnabled = product.reminderEnabled;
    _reminderOffsetsDays = List<int>.from(
      product.reminderOffsetsDays.isEmpty
          ? ReminderSchedule.defaultOffsetsDays
          : product.reminderOffsetsDays,
    );
  }

  @override
  void dispose() {
    _products?.removeListener(_onProductsChanged);
    _nameController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _serialController.dispose();
    _priceController.dispose();
    _currencyController.dispose();
    _sellerNameController.dispose();
    _sellerPhoneController.dispose();
    _sellerAddressController.dispose();
    _durationController.dispose();
    _warrantyNotesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  static const int _maxDurationValue = 120;

  int get _durationValue {
    final parsed = int.tryParse(_durationController.text.trim());
    if (parsed == null || parsed < 1) return 1;
    if (parsed > _maxDurationValue) return _maxDurationValue;
    return parsed;
  }

  void _bumpDuration(int delta) {
    final next = (_durationValue + delta).clamp(1, _maxDurationValue);
    _setDurationText('$next');
  }

  void _setDurationText(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      _durationController.value = const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
      setState(() => _dirty = true);
      return;
    }
    var value = int.tryParse(digits) ?? 0;
    if (value < 0) value = 0;
    if (value > _maxDurationValue) value = _maxDurationValue;
    // Disallow 0 / negative as a committed value — keep typing empty briefly,
    // but steppers and blur normalize to at least 1.
    final text = value == 0 ? '' : '$value';
    _durationController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _dirty = true);
  }

  void _normalizeDurationField() {
    if (_durationController.text.trim().isEmpty || _durationValue < 1) {
      _setDurationText('1');
    }
  }

  CalendarDate? get _previewExpiry {
    final durationValue = int.tryParse(_durationController.text.trim());
    try {
      return WarrantyCalculator.calculateExpiry(
        WarrantyInput(
          productName: _nameController.text,
          purchaseDate: _purchaseDate,
          mode: _mode,
          durationValue: durationValue,
          durationUnit: _durationUnit,
          manualExpiryDate: _manualExpiry,
        ),
      );
    } catch (_) {
      return _mode == WarrantyMode.manualExpiry ? _manualExpiry : null;
    }
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.unsavedChangesTitle),
        content: Text(l10n.unsavedChangesBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keepEditingAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.discardAction),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _pickDate({required bool purchase}) async {
    final initial = purchase
        ? _purchaseDate.toDateTimeLocal()
        : (_manualExpiry ?? _purchaseDate).toDateTimeLocal();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      final date = CalendarDate.fromDateTime(picked);
      if (purchase) {
        _purchaseDate = date;
      } else {
        _manualExpiry = date;
      }
      _dirty = true;
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final durationValue = int.tryParse(_durationController.text.trim());
    final input = WarrantyInput(
      productName: _nameController.text,
      purchaseDate: _purchaseDate,
      mode: _mode,
      durationValue: durationValue,
      durationUnit: _durationUnit,
      manualExpiryDate: _manualExpiry,
    );
    final validation = WarrantyValidator.validate(input);
    if (!validation.isValid) {
      final message = validationErrorLabel(l10n, validation.errors.first);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final products = AppScope.of(context).products;
      final priceText = _priceController.text.trim();
      int? priceMinor;
      if (priceText.isNotEmpty) {
        final parsed = double.tryParse(priceText);
        if (parsed != null) {
          priceMinor = (parsed * 100).round();
        }
      }

      if (widget.isEditing && _existing != null) {
        await products.updateProduct(
          Product(
            id: _existing!.id,
            name: _nameController.text.trim(),
            categoryId: _categoryId,
            brand: _emptyToNull(_brandController.text),
            model: _emptyToNull(_modelController.text),
            serialNumber: _emptyToNull(_serialController.text),
            purchaseDate: _purchaseDate,
            purchasePriceMinor: priceMinor,
            currencyCode: _emptyToNull(_currencyController.text)?.toUpperCase(),
            sellerName: _emptyToNull(_sellerNameController.text),
            sellerPhone: _emptyToNull(_sellerPhoneController.text),
            sellerAddress: _emptyToNull(_sellerAddressController.text),
            warrantyMode: _mode,
            warrantyDurationValue: _mode == WarrantyMode.duration
                ? durationValue
                : null,
            warrantyDurationUnit: _mode == WarrantyMode.duration
                ? _durationUnit
                : null,
            warrantyExpiryDate: _mode == WarrantyMode.manualExpiry
                ? _manualExpiry
                : null,
            warrantyNotes: _emptyToNull(_warrantyNotesController.text),
            notes: _emptyToNull(_notesController.text),
            reminderEnabled: _reminderEnabled,
            reminderOffsetsDays: _reminderOffsetsDays,
            createdAt: _existing!.createdAt,
            updatedAt: _existing!.updatedAt,
          ),
        );
      } else {
        final created = await products.createProduct(
          NewProduct(
            name: _nameController.text.trim(),
            categoryId: _categoryId,
            brand: _emptyToNull(_brandController.text),
            model: _emptyToNull(_modelController.text),
            serialNumber: _emptyToNull(_serialController.text),
            purchaseDate: _purchaseDate,
            purchasePriceMinor: priceMinor,
            currencyCode: _emptyToNull(_currencyController.text)?.toUpperCase(),
            sellerName: _emptyToNull(_sellerNameController.text),
            sellerPhone: _emptyToNull(_sellerPhoneController.text),
            sellerAddress: _emptyToNull(_sellerAddressController.text),
            warrantyMode: _mode,
            warrantyDurationValue: _mode == WarrantyMode.duration
                ? durationValue
                : null,
            warrantyDurationUnit: _mode == WarrantyMode.duration
                ? _durationUnit
                : null,
            warrantyExpiryDate: _mode == WarrantyMode.manualExpiry
                ? _manualExpiry
                : null,
            warrantyNotes: _emptyToNull(_warrantyNotesController.text),
            notes: _emptyToNull(_notesController.text),
            reminderEnabled: _reminderEnabled,
            reminderOffsetsDays: _reminderOffsetsDays,
          ),
        );
        if (!mounted) return;
        _dirty = false;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.productSaved)));
        // Keep shell under details so the user can go back.
        context.pushReplacement(AppRoutes.productDetails(created.id));
        return;
      }

      if (!mounted) return;
      _dirty = false;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.productSaved)));
      context.pop();
    } on FreeTierLimitException catch (error) {
      if (!mounted) return;
      await showFreeTierLimitDialog(context, error);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFormat = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    );

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (!mounted) return;
        // ignore: use_build_context_synchronously
        if (discard) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isEditing ? l10n.editProductAction : l10n.addProductAction,
          ),
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: l10n.closeAction,
            onPressed: () async {
              final discard = await _confirmDiscard();
              if (!mounted) return;
              // ignore: use_build_context_synchronously
              if (discard) context.pop();
            },
          ),
        ),
        body: BottomSafeArea(
          child: _loading
              ? Center(child: Text(l10n.loadingLabel))
              : _loadError != null
              ? Center(child: Text(l10n.errorGeneric))
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: ScreenInsets.scroll(context: context),
                    children: [
                      Text(
                        l10n.sectionProductInfo,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: '${l10n.fieldName} *',
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (_) => _markDirty(),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.validationNameBlank;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        // ignore: deprecated_member_use
                        value: _categoryId,
                        decoration: InputDecoration(
                          labelText: '${l10n.fieldCategory} *',
                        ),
                        items: _categories
                            .map(
                              (c) => DropdownMenuItem(
                                value: c.id,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(categoryIcon(c.id), size: 20),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        categoryLabel(l10n, c.id),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _categoryId = value;
                            _dirty = true;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _brandController,
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.fieldBrand} (${l10n.optionalLabel})',
                        ),
                        onChanged: (_) => _markDirty(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _modelController,
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.fieldModel} (${l10n.optionalLabel})',
                        ),
                        onChanged: (_) => _markDirty(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _serialController,
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.fieldSerialNumber} (${l10n.optionalLabel})',
                        ),
                        onChanged: (_) => _markDirty(),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.sectionPurchaseInfo,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('${l10n.fieldPurchaseDate} *'),
                        subtitle: Text(
                          dateFormat.format(_purchaseDate.toDateTimeLocal()),
                        ),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: () => _pickDate(purchase: true),
                      ),
                      TextFormField(
                        controller: _priceController,
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.fieldPurchasePrice} (${l10n.optionalLabel})',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _markDirty(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _currencyController,
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.fieldCurrency} (${l10n.optionalLabel})',
                        ),
                        textCapitalization: TextCapitalization.characters,
                        onChanged: (_) => _markDirty(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _sellerNameController,
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.fieldSellerName} (${l10n.optionalLabel})',
                        ),
                        onChanged: (_) => _markDirty(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _sellerPhoneController,
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.fieldSellerPhone} (${l10n.optionalLabel})',
                        ),
                        keyboardType: TextInputType.phone,
                        onChanged: (_) => _markDirty(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _sellerAddressController,
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.fieldSellerAddress} (${l10n.optionalLabel})',
                        ),
                        onChanged: (_) => _markDirty(),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.sectionWarranty,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ...WarrantyMode.values.map(
                        (mode) => RadioListTile<WarrantyMode>(
                          contentPadding: EdgeInsets.zero,
                          title: Text(warrantyModeLabel(l10n, mode)),
                          value: mode,
                          // ignore: deprecated_member_use
                          groupValue: _mode,
                          // ignore: deprecated_member_use
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _mode = value;
                              _dirty = true;
                            });
                          },
                        ),
                      ),
                      if (_mode == WarrantyMode.duration) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _durationController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(3),
                                ],
                                decoration: InputDecoration(
                                  labelText: l10n.fieldDurationValue,
                                  suffixIcon: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 24,
                                        ),
                                        icon: const Icon(
                                          Icons.keyboard_arrow_up,
                                          size: 22,
                                        ),
                                        onPressed:
                                            _durationValue >= _maxDurationValue
                                            ? null
                                            : () => _bumpDuration(1),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 24,
                                        ),
                                        icon: const Icon(
                                          Icons.keyboard_arrow_down,
                                          size: 22,
                                        ),
                                        onPressed: _durationValue <= 1
                                            ? null
                                            : () => _bumpDuration(-1),
                                      ),
                                    ],
                                  ),
                                ),
                                onChanged: (value) {
                                  // Strip anything that slipped through; clamp max.
                                  final digits = value.replaceAll(
                                    RegExp(r'[^0-9]'),
                                    '',
                                  );
                                  if (digits != value) {
                                    _setDurationText(digits);
                                    return;
                                  }
                                  final parsed = int.tryParse(digits);
                                  if (parsed != null &&
                                      parsed > _maxDurationValue) {
                                    _setDurationText('$_maxDurationValue');
                                    return;
                                  }
                                  _markDirty();
                                  setState(() {});
                                },
                                onEditingComplete: _normalizeDurationField,
                                onTapOutside: (_) => _normalizeDurationField(),
                                validator: (value) {
                                  final parsed = int.tryParse(
                                    value?.trim() ?? '',
                                  );
                                  if (parsed == null || parsed < 1) {
                                    return l10n.validationDurationInvalid;
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child:
                                  DropdownButtonFormField<WarrantyDurationUnit>(
                                    // ignore: deprecated_member_use
                                    value: _durationUnit,
                                    decoration: InputDecoration(
                                      labelText: l10n.fieldDurationUnit,
                                    ),
                                    items: WarrantyDurationUnit.values
                                        .map(
                                          (unit) => DropdownMenuItem(
                                            value: unit,
                                            child: Text(
                                              durationUnitLabel(l10n, unit),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      if (value == null) return;
                                      setState(() {
                                        _durationUnit = value;
                                        _dirty = true;
                                      });
                                    },
                                  ),
                            ),
                          ],
                        ),
                      ],
                      if (_mode == WarrantyMode.manualExpiry)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('${l10n.fieldManualExpiry} *'),
                          subtitle: Text(
                            _manualExpiry == null
                                ? l10n.requiredField
                                : dateFormat.format(
                                    _manualExpiry!.toDateTimeLocal(),
                                  ),
                          ),
                          trailing: const Icon(Icons.calendar_today),
                          onTap: () => _pickDate(purchase: false),
                        ),
                      if (_previewExpiry != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          '${l10n.fieldExpiryPreview}: '
                          '${dateFormat.format(_previewExpiry!.toDateTimeLocal())}',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        l10n.expiryExplanation,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _warrantyNotesController,
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.fieldWarrantyNotes} (${l10n.optionalLabel})',
                        ),
                        maxLines: 2,
                        onChanged: (_) => _markDirty(),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.sectionReminders,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.fieldReminderEnabled),
                        value: _reminderEnabled,
                        onChanged: (value) {
                          setState(() {
                            _reminderEnabled = value;
                            _dirty = true;
                          });
                        },
                      ),
                      if (_reminderEnabled)
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final days
                                in AppInfo.supportedReminderOffsetsDays)
                              FilterChip(
                                label: Text(
                                  l10n.settingsReminderOffsetDays(days),
                                ),
                                selected: _reminderOffsetsDays.contains(days),
                                onSelected: (selected) {
                                  setState(() {
                                    if (selected) {
                                      if (!_reminderOffsetsDays.contains(
                                        days,
                                      )) {
                                        _reminderOffsetsDays = [
                                          ..._reminderOffsetsDays,
                                          days,
                                        ]..sort((a, b) => b.compareTo(a));
                                      }
                                    } else if (_reminderOffsetsDays.length >
                                        1) {
                                      _reminderOffsetsDays = [
                                        ..._reminderOffsetsDays,
                                      ]..remove(days);
                                    }
                                    _dirty = true;
                                  });
                                },
                              ),
                          ],
                        ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.sectionNotes,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _notesController,
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.fieldNotes} (${l10n.optionalLabel})',
                        ),
                        maxLines: 3,
                        onChanged: (_) => _markDirty(),
                      ),
                      const SizedBox(height: 24),
                      if (_existing != null) ...[
                        ProductPhotosSection(
                          productId: _existing!.id,
                          attachments: _existing!.attachments,
                        ),
                        const SizedBox(height: 16),
                        AttachmentSection(
                          productId: _existing!.id,
                          attachments: _existing!.attachments,
                        ),
                      ] else
                        Text(l10n.attachmentsAfterSave),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _saving ? null : _save,
                        child: Text(
                          _saving ? l10n.loadingLabel : l10n.saveAction,
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
