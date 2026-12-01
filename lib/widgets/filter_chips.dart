import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';

/// Honest filter row: All / Favorites / Recently Played.
class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.filters,
    required this.selected,
    required this.onSelected,
  });

  final List<String> filters;
  final String selected;
  final ValueChanged<String> onSelected;

  static const double _height = 36;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        primary: false,
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = filter == selected;

          return GestureDetector(
            key: Key('filter_$filter'),
            onTap: () => onSelected(filter),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: 'Filter $filter',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.elevated,
                  borderRadius: BorderRadius.circular(AppSpacing.xl),
                ),
                child: Text(
                  filter,
                  maxLines: 1,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isSelected
                        ? AppColors.background
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
