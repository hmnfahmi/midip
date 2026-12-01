import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import '../models/song.dart';
import '../widgets/empty_section.dart';
import '../widgets/recommended_section.dart';
import '../widgets/section_header.dart';

/// Favorites tab: only songs the user has favorited.
class FavoritesTab extends StatelessWidget {
  const FavoritesTab({
    super.key,
    required this.songs,
    this.onSongTap,
    this.onToggleFavorite,
  });

  final List<Song> songs;
  final ValueChanged<Song>? onSongTap;
  final ValueChanged<Song>? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Favorites'),
        const SizedBox(height: AppSpacing.md),
        if (songs.isEmpty)
          const EmptySection(
            message: 'No favorites yet. Tap the heart on any track.',
          )
        else
          RecommendedSection(
            songs: songs,
            onSongTap: onSongTap,
            isFavorite: (_) => true,
            onToggleFavorite: onToggleFavorite,
          ),
      ],
    );
  }
}
