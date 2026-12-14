import 'package:flutter/material.dart';

import '../../../core/database/built_in_categories.dart';

/// Material icon for a built-in (or unknown) product category.
IconData categoryIcon(String categoryId) {
  return switch (categoryId) {
    BuiltInCategoryIds.mobilePhones => Icons.smartphone_outlined,
    BuiltInCategoryIds.computersLaptops => Icons.laptop_mac_outlined,
    BuiltInCategoryIds.tvsEntertainment => Icons.tv_outlined,
    BuiltInCategoryIds.homeAppliances => Icons.home_outlined,
    BuiltInCategoryIds.kitchenAppliances => Icons.kitchen_outlined,
    BuiltInCategoryIds.furniture => Icons.chair_outlined,
    BuiltInCategoryIds.vehiclesAccessories => Icons.two_wheeler_outlined,
    BuiltInCategoryIds.toolsEquipment => Icons.handyman_outlined,
    BuiltInCategoryIds.fashionAccessories => Icons.checkroom_outlined,
    BuiltInCategoryIds.other => Icons.category_outlined,
    _ => Icons.category_outlined,
  };
}

/// Soft tinted circle with the category icon — used in lists.
class CategoryIconBadge extends StatelessWidget {
  const CategoryIconBadge({
    required this.categoryId,
    this.size = 44,
    super.key,
  });

  final String categoryId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        categoryIcon(categoryId),
        size: size * 0.48,
        color: scheme.onPrimaryContainer,
      ),
    );
  }
}
