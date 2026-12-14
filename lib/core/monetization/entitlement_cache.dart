import 'package:shared_preferences/shared_preferences.dart';

/// Local cache of last-known Pro status for offline use.
///
/// Not proof of purchase by itself — [EntitlementService] refreshes from billing.
class EntitlementCache {
  EntitlementCache(this._prefs);

  final SharedPreferences _prefs;

  static const _isProKey = 'entitlement_is_pro';
  static const _sourceKey = 'entitlement_source';
  static const _updatedAtKey = 'entitlement_updated_at';

  bool get isPro => _prefs.getBool(_isProKey) ?? false;

  String? get source => _prefs.getString(_sourceKey);

  DateTime? get updatedAt {
    final millis = _prefs.getInt(_updatedAtKey);
    if (millis == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
  }

  Future<void> setPro({required bool isPro, required String source}) async {
    await _prefs.setBool(_isProKey, isPro);
    await _prefs.setString(_sourceKey, source);
    await _prefs.setInt(
      _updatedAtKey,
      DateTime.now().toUtc().millisecondsSinceEpoch,
    );
  }
}
