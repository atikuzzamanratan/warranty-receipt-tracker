/// Stable Android/iOS local notification IDs for product reminder offsets.
abstract final class ReminderIds {
  /// Positive 31-bit id derived from product id + days-before offset.
  static int forProductOffset(String productId, int daysBefore) {
    final value = Object.hash(productId, daysBefore) & 0x7fffffff;
    // Avoid 0 which some platforms treat specially.
    return value == 0 ? 1 : value;
  }

  static List<int> forProduct(String productId, List<int> offsetsDays) {
    return offsetsDays
        .map((days) => forProductOffset(productId, days))
        .toList(growable: false);
  }
}
