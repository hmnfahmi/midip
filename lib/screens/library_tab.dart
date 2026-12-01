import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import '../models/song.dart';
import '../widgets/empty_section.dart';
import '../widgets/recommended_section.dart';
import '../widgets/section_header.dart';

/// Library tab: the full local catalogue, browsable as a grid.
class LibraryTab extends StatelessWidget {
  const LibraryTab({
    super.key,
    required this.songs,
    this.onSongTap,
    this.isFavorite,
    this.onToggleFavorite,
  });

  final List<Song> songs;
  final ValueChanged<Song>? onSongTap;
  final bool Function(Song song)? isFavorite;
  final ValueChanged<Song>? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Your Library'),
        const SizedBox(height: AppSpacing.md),
        if (songs.isEmpty)
          const EmptySection(message: 'The catalogue is empty.')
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
