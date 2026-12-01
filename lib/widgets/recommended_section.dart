import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import '../models/song.dart';
import 'track_card.dart';

/// Responsive two-column grid for the Recommended section.
class RecommendedSection extends StatelessWidget {
  const RecommendedSection({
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

  /// Column count follows the available width so cards stay comfortable on
  /// narrow phones; the reference viewport resolves to two columns.
  static const double _minCardWidth = 150;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = (width / _minCardWidth).floor().clamp(2, 3);
        final cardWidth = (width - AppSpacing.md * (columns - 1)) / columns;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: songs.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.xl,
            mainAxisExtent: cardWidth + 50,
          ),
          itemBuilder: (context, index) {
            final song = songs[index];

            return TrackCard(
              song: song,
              onTap: onSongTap == null ? null : () => onSongTap!(song),
              isFavorite: isFavorite?.call(song) ?? false,
              onToggleFavorite: onToggleFavorite == null
                  ? null
                  : () => onToggleFavorite!(song),
            );
          },
        );
      },
    );
  }
}
