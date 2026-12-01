import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';
import '../models/song.dart';
import 'artwork_widget.dart';

/// Persistent mini player. Simulated playback only.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({
    super.key,
    this.song,
    this.isPlaying = false,
    this.onTogglePlay,
  });

  final Song? song;
  final bool isPlaying;
  final VoidCallback? onTogglePlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = song;

    return Container(
      height: 68,
      padding: const EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.elevated,
        borderRadius: BorderRadius.circular(AppSpacing.lg),
      ),
      child: Row(
        children: [
          ArtworkWidget(
            imagePath: current?.image,
            size: 44,
            borderRadius: AppSpacing.sm,
            semanticLabel: 'Now playing artwork',
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  current?.title ?? 'Nothing playing',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  current?.artist ?? 'Tap a track to start',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            onPressed: current == null ? null : onTogglePlay,
            tooltip: isPlaying ? 'Pause' : 'Play',
            iconSize: 26,
            style: IconButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
            ),
            icon: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
