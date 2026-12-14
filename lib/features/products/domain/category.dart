class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.nameKey,
    required this.isBuiltIn,
    required this.sortOrder,
    required this.createdAt,
  });

  final String id;
  final String nameKey;
  final bool isBuiltIn;
  final int sortOrder;
  final DateTime createdAt;
}
