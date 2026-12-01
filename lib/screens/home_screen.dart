import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_spacing.dart';
import '../models/song.dart';
import '../providers/music_provider.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/empty_section.dart';
import '../widgets/featured_playlist.dart';
import '../widgets/filter_chips.dart';
import '../widgets/home_header.dart';
import '../widgets/mini_player.dart';
import '../widgets/playlist_detail.dart';
import '../widgets/recently_played.dart';
import '../widgets/recommended_section.dart';
import '../widgets/search_section.dart';
import '../widgets/section_header.dart';
import 'favorites_tab.dart';
import 'library_tab.dart';
import 'profile_tab.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MusicProvider>();

    void openSong(Song song) => provider.playSong(song);
    void toggleFavorite(Song song) => provider.toggleFavorite(song.id);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          key: const PageStorageKey<String>('home_scroll'),
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          // Bottom padding reserves room so the last row can always be
          // scrolled clear of the persistent mini player and navigation bar.
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.lg,
            AppSpacing.pageHorizontal,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              switch (provider.selectedTab) {
                AppTabs.library => LibraryTab(
                  songs: provider.songs,
                  onSongTap: openSong,
                  isFavorite: (song) => provider.isFavorite(song.id),
                  onToggleFavorite: toggleFavorite,
                ),
                AppTabs.favorites => FavoritesTab(
                  songs: provider.favoriteSongs,
                  onSongTap: openSong,
                  onToggleFavorite: toggleFavorite,
                ),
                AppTabs.profile => const ProfileTab(),
                _ => _DiscoverTab(provider: provider),
              },
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.sm,
            AppSpacing.pageHorizontal,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MiniPlayer(
                song: provider.currentSong,
                isPlaying: provider.isPlaying,
                onTogglePlay: provider.togglePlayPause,
              ),
              const SizedBox(height: AppSpacing.sm),
              BottomNavigation(
                selectedIndex: provider.selectedTab,
                onSelect: (index) {
                  // Returning to Discover also leaves any open playlist detail.
                  if (index == AppTabs.discover) provider.closePlaylist();
                  provider.selectTab(index);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoverTab extends StatelessWidget {
  const _DiscoverTab({required this.provider});

  final MusicProvider provider;

  @override
  Widget build(BuildContext context) {
    final playlists = provider.playlists;
    final recent = provider.recentlyPlayedSongs;
    final openedPlaylist = provider.openedPlaylist;

    void openSong(Song song) => provider.playSong(song);
    void toggleFavorite(Song song) => provider.toggleFavorite(song.id);

    if (openedPlaylist != null) {
      return PlaylistDetail(
        title: openedPlaylist.name,
        description: openedPlaylist.description,
        imagePath: openedPlaylist.image,
        songs: provider.getPlaylistSongs(openedPlaylist.id),
        onBack: provider.closePlaylist,
        onSongTap: openSong,
        isFavorite: (song) => provider.isFavorite(song.id),
        onToggleFavorite: toggleFavorite,
      );
    }

    final query = provider.searchQuery.trim();
    // filteredSongs already combines the active filter and the search query.
    final results = provider.filteredSongs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeHeader(),
        const SizedBox(height: AppSpacing.xl),
        SearchSection(
          query: provider.searchQuery,
          onChanged: provider.setSearchQuery,
        ),
        const SizedBox(height: AppSpacing.lg),
        FilterChips(
          filters: provider.filters,
          selected: provider.selectedFilter,
          onSelected: provider.setFilter,
        ),
        if (query.isEmpty) ...[
          if (playlists.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'Featured'),
            const SizedBox(height: AppSpacing.md),
            FeaturedPlaylist(
              playlist: playlists.first,
              onTap: () => provider.openPlaylist(playlists.first.id),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(title: 'Recently Played', trailing: 'See all'),
          const SizedBox(height: AppSpacing.md),
          if (recent.isEmpty)
            const EmptySection(
              message: 'Nothing played yet. Start with a recommended track.',
            )
          else
            RecentlyPlayed(
              songs: recent,
              onSongTap: openSong,
              isFavorite: (song) => provider.isFavorite(song.id),
              onToggleFavorite: toggleFavorite,
            ),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(title: 'Recommended'),
          const SizedBox(height: AppSpacing.md),
          if (results.isEmpty)
            EmptySection(
              message: switch (provider.selectedFilter) {
                MusicFilters.favorites =>
                  'No favorites yet. Tap the heart on any track.',
                MusicFilters.recentlyPlayed =>
                  'No recent tracks yet. Play something first.',
                _ => 'No tracks available.',
              },
            )
          else
            RecommendedSection(
              songs: results,
              onSongTap: openSong,
              isFavorite: (song) => provider.isFavorite(song.id),
              onToggleFavorite: toggleFavorite,
            ),
        ] else ...[
          const SizedBox(height: AppSpacing.xl),
          SectionHeader(
            title:
                '${results.length} ${results.length == 1 ? 'result' : 'results'}',
          ),
          const SizedBox(height: AppSpacing.md),
          if (results.isEmpty)
            EmptySection(message: 'No matches for "${provider.searchQuery}".')
          else
            RecommendedSection(
              songs: results,
              onSongTap: openSong,
              isFavorite: (song) => provider.isFavorite(song.id),
              onToggleFavorite: toggleFavorite,
            ),
        ],
      ],
    );
  }
}
