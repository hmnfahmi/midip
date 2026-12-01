import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/song.dart';
import 'artwork_widget.dart';

/// Shared square-track card used by Recently Played, Recommended, and the
/// playlist detail view. Sizes itself from the incoming width.
class TrackCard extends StatelessWidget {
  const TrackCard({
    super.key,
    required this.song,
    this.borderRadius = 12,
    this.onTap,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  final Song song;
  final double borderRadius;
  final VoidCallback? onTap;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ArtworkWidget(
                    imagePath: song.image,
                    size: constraints.maxWidth,
                    borderRadius: borderRadius,
                    semanticLabel: '${song.title} artwork',
                  ),
                  if (onToggleFavorite != null)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: _FavoriteButton(
                        isFavorite: isFavorite,
                        onPressed: onToggleFavorite!,
                        songTitle: song.title,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                song.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(height: 1.2),
              ),
              const SizedBox(height: 1),
              Text(
                song.artist ?? 'Unknown artist',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.2,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.isFavorite,
    required this.onPressed,
    required this.songTitle,
  });

  final bool isFavorite;
  final VoidCallback onPressed;
  final String songTitle;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
      iconSize: 18,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.background.withValues(alpha: 0.55),
      ),
      icon: Icon(
        isFavorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
        color: isFavorite ? AppColors.primary : AppColors.textPrimary,
        semanticLabel: isFavorite
            ? '$songTitle is a favorite'
            : '$songTitle is not a favorite',
      ),
    );
  }
}
