import '../../warranties/domain/warranty_status.dart';

/// One-shot filter applied when opening My stuff from a Home summary card.
abstract final class ProductsFilterRequest {
  static bool _pending = false;
  static WarrantyStatus? _status;

  /// Request My stuff to open with [status] (null = show all items).
  static void request(WarrantyStatus? status) {
    _pending = true;
    _status = status;
  }

  /// Applies and clears a pending request. Returns true if one was consumed.
  static bool take(void Function(WarrantyStatus? status) apply) {
    if (!_pending) return false;
    _pending = false;
    apply(_status);
    return true;
  }
}
