import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Reusable artwork tile for songs, playlists, and avatars.
///
/// Shows [imagePath] when it exists; otherwise renders a designed fallback
/// (elevated surface, disc icon, restrained lime accent). A failed asset
/// decode also falls back, so missing or broken artwork never crashes.
class ArtworkWidget extends StatelessWidget {
  const ArtworkWidget({
    super.key,
    this.imagePath,
    this.size = 96,
    this.borderRadius = 12,
    this.icon = Icons.album_outlined,
    this.semanticLabel,
  });

  final String? imagePath;
  final double size;
  final double borderRadius;
  final IconData icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          width: size,
          height: size,
          child: path == null || path.isEmpty
              ? _Fallback(size: size, icon: icon)
              : Image.asset(
                  path,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _Fallback(size: size, icon: icon),
                ),
        ),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.size, required this.icon});

  final double size;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.elevated, AppColors.surface],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: (size * 0.32).clamp(14, 96),
        color: AppColors.primary.withValues(alpha: 0.55),
      ),
    );
  }
}
