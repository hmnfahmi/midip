import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import '../models/song.dart';
import 'track_card.dart';

/// Horizontal track list for the Recently Played section.
///
/// Sits inside the main vertical scroll view, so the height is fixed and the
/// list never competes with the parent gesture arena for vertical drags.
class RecentlyPlayed extends StatelessWidget {
  const RecentlyPlayed({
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

  static const double _cardWidth = 128;
  static const double _cardHeight = _cardWidth + 50;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _cardHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        primary: false,
        clipBehavior: Clip.none,
        itemCount: songs.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final song = songs[index];

          return SizedBox(
            width: _cardWidth,
            height: _cardHeight,
            child: TrackCard(
              song: song,
              onTap: onSongTap == null ? null : () => onSongTap!(song),
              isFavorite: isFavorite?.call(song) ?? false,
              onToggleFavorite: onToggleFavorite == null
                  ? null
                  : () => onToggleFavorite!(song),
            ),
          );
        },
      ),
    );
  }
}
