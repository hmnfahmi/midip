import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';
import '../widgets/artwork_widget.dart';
import '../widgets/section_header.dart';

/// Profile tab placeholder. Profile editing is outside the UTS scope; this
/// screen says so instead of pretending to be functional.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key, this.displayName = 'MiDiP Listener'});

  final String displayName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Profile'),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            const ArtworkWidget(
              size: 72,
              borderRadius: 36,
              icon: Icons.person_outline_rounded,
              semanticLabel: 'Profile avatar',
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Local demo account', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.md),
          ),
          child: Text(
            'Profile settings are not part of this build. Favorites and recent '
            'activity are stored in memory only and reset when the app closes.',
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
