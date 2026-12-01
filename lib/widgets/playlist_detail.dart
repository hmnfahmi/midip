import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';
import '../models/song.dart';
import 'artwork_widget.dart';
import 'recommended_section.dart';

/// Lightweight playlist detail shown inside the Discover tab.
///
/// Replaces the browse content rather than pushing a new route, so there is
/// no navigation dependency and returning is a single state change.
class PlaylistDetail extends StatelessWidget {
  const PlaylistDetail({
    super.key,
    required this.title,
    required this.description,
    this.imagePath,
    required this.songs,
    required this.onBack,
    this.onSongTap,
    this.isFavorite,
    this.onToggleFavorite,
  });

  final String title;
  final String description;
  final String? imagePath;
  final List<Song> songs;
  final VoidCallback onBack;
  final ValueChanged<Song>? onSongTap;
  final bool Function(Song song)? isFavorite;
  final ValueChanged<Song>? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: onBack,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            foregroundColor: AppColors.textSecondary,
            minimumSize: const Size(48, 40),
            alignment: Alignment.centerLeft,
          ),
          icon: const Icon(Icons.arrow_back_rounded, size: 18),
          label: const Text('Discover'),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            ArtworkWidget(
              imagePath: imagePath,
              size: 96,
              icon: Icons.queue_music_rounded,
              semanticLabel: '$title artwork',
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          songs.length == 1 ? '1 track' : '${songs.length} tracks',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        if (songs.isEmpty)
          Text('No tracks available.', style: theme.textTheme.bodySmall)
        else
          RecommendedSection(
            songs: songs,
            onSongTap: onSongTap,
            isFavorite: isFavorite,
            onToggleFavorite: onToggleFavorite,
          ),
      ],
    );
  }
}
