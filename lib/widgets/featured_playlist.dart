import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';
import '../models/playlist.dart';
import 'artwork_widget.dart';

/// Prominent featured playlist card with artwork, scrim, and title.
class FeaturedPlaylist extends StatelessWidget {
  const FeaturedPlaylist({super.key, required this.playlist, this.onTap});

  final Playlist playlist;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trackCount = playlist.songIds.length;
    final trackLabel = trackCount == 1 ? '1 track' : '$trackCount tracks';

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.lg),
      child: AspectRatio(
        aspectRatio: 1.5,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LayoutBuilder(
              builder: (context, constraints) => ArtworkWidget(
                imagePath: playlist.image,
                size: constraints.maxWidth,
                borderRadius: 0,
                icon: Icons.queue_music_rounded,
                semanticLabel: '${playlist.name} artwork',
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xF2101714), Color(0x59101714)],
                ),
              ),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: onTap, splashColor: Colors.transparent),
              ),
            ),
            IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'FEATURED PLAYLIST',
                      maxLines: 1,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.primary,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      playlist.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      trackLabel,
                      maxLines: 1,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
