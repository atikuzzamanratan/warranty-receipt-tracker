enum FreeTierLimitKind { products, attachments }

/// Thrown when a free-tier quota would be exceeded.
class FreeTierLimitException implements Exception {
  const FreeTierLimitException(this.kind, {required this.limit});

  final FreeTierLimitKind kind;
  final int limit;

  @override
  String toString() => 'FreeTierLimitException($kind, limit: $limit)';
}
