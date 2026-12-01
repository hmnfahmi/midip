import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';

/// Bottom navigation shell: Discover, Library, Favorites, Profile.
/// Selection is visual only; single-screen scope (Phase 6 wires state).
class BottomNavigation extends StatelessWidget {
  const BottomNavigation({
    super.key,
    required this.selectedIndex,
    this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int>? onSelect;

  static const List<_NavItem> _items = [
    _NavItem('Discover', Icons.explore_outlined, Icons.explore_rounded),
    _NavItem(
      'Library',
      Icons.library_music_outlined,
      Icons.library_music_rounded,
    ),
    _NavItem('Favorites', Icons.favorite_outline, Icons.favorite_rounded),
    _NavItem('Profile', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Row(
        key: const Key('bottom_navigation'),
        children: [
          for (var i = 0; i < _items.length; i++)
            Expanded(
              child: _NavButton(
                key: Key('nav_${_items[i].label}'),
                item: _items[i],
                isSelected: i == selectedIndex,
                onTap: onSelect == null ? null : () => onSelect!(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    super.key,
    required this.item,
    required this.isSelected,
    this.onTap,
  });

  final _NavItem item;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isSelected ? AppColors.primary : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.md),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: item.label,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? item.selectedIcon : item.icon,
              size: 22,
              color: color,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
