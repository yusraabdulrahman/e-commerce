import 'package:flutter/material.dart';

/// Horizontal, scrollable list of category chips. "All" is synthesized
/// locally (null category) so the provider stays agnostic of UI labels.
class CategoryChipList extends StatelessWidget {
  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const CategoryChipList({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  String _label(String category) {
    if (category.isEmpty) return category;
    return category[0].toUpperCase() + category.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = selected == null;
            return ChoiceChip(
              label: const Text('All'),
              selected: isSelected,
              onSelected: (_) => onSelected(null),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            );
          }
          final category = categories[index - 1];
          final isSelected = selected == category;
          return ChoiceChip(
            label: Text(_label(category)),
            selected: isSelected,
            onSelected: (_) => onSelected(category),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          );
        },
      ),
    );
  }
}
