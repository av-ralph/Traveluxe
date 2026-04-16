import 'package:flutter/material.dart';
import 'package:hotel_booking/models/category_model.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class CategorySelector extends StatelessWidget {
  final List<Category> categories;
  final String? selectedCategoryId;
  final Function(String?) onCategorySelected;

  const CategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
  });

  IconData _getIcon(String name) {
    switch (name.toLowerCase()) {
      case 'all':
        return Icons.grid_view_rounded;
      case 'hotel':
        return Icons.hotel_rounded;
      case 'resort':
        return Icons.pool_rounded;
      case 'villa':
        return Icons.villa_rounded;
      case 'apartment':
        return Icons.apartment_rounded;
      case 'beach':
        return Icons.beach_access_rounded;
      default:
        return Icons.location_city_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allCategories = [
      Category(id: 'all', name: 'All'),
      ...categories,
    ];

    return SizedBox(
      height: 48,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: allCategories.length,
        itemBuilder: (context, index) {
          final category = allCategories[index];
          
          bool isSelected;
          if (category.id == 'all') {
            isSelected = selectedCategoryId == null || selectedCategoryId == 'all';
          } else {
            isSelected = selectedCategoryId == category.id;
          }

          return GestureDetector(
            onTap: () {
              if (category.id == 'all') {
                onCategorySelected(null);
              } else {
                onCategorySelected(category.id);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isSelected
                    ? (theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor)
                    : theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? (theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor)
                      : theme.dividerColor.withOpacity(0.1),
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: (theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor).withOpacity(0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  Icon(
                    _getIcon(category.name),
                    size: 18,
                    color: isSelected 
                        ? (theme.brightness == Brightness.dark ? Colors.white : AppTheme.accentColor) 
                        : (theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : AppTheme.textSecondary),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    category.name,
                    style: TextStyle(
                      color: isSelected 
                          ? Colors.white 
                          : (theme.brightness == Brightness.dark ? AppTheme.darkTextPrimary : AppTheme.textPrimary),
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
