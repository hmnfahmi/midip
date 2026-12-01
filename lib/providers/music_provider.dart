import 'package:flutter/foundation.dart';

import '../data/dummy/playlists_data.dart';
import '../data/dummy/songs_data.dart';
import '../models/playlist.dart';
import '../models/song.dart';

/// Filters that can be offered honestly: the catalogue has no trustworthy
/// genre metadata, so only these three are exposed.
class MusicFilters {
  MusicFilters._();

  static const String all = 'All';
  static const String favorites = 'Favorites';
  static const String recentlyPlayed = 'Recently Played';

  static const List<String> values = [all, favorites, recentlyPlayed];
}

/// Bottom navigation destinations. Kept as plain constants so the shell stays
/// lightweight and a beginner can follow the mapping.
class AppTabs {
  AppTabs._();

  static const int discover = 0;
  static const int library = 1;
  static const int favorites = 2;
  static const int profile = 3;
}

class MusicProvider extends ChangeNotifier {
  final List<Song> _songs = songsData;
  final List<Playlist> _playlists = playlistsData;

  String _selectedFilter = MusicFilters.all;
  String _searchQuery = '';

  Song? _currentSong;
  bool _isPlaying = false;

  final Set<String> _favoriteSongIds = {};

  final List<String> _recentSongIds = ['song_002', 'song_010', 'song_022'];

  int _selectedTab = AppTabs.discover;
  String? _openedPlaylistId;

  String get selectedFilter => _selectedFilter;

  String get searchQuery => _searchQuery;

  Song? get currentSong => _currentSong;

  bool get isPlaying => _isPlaying;

  List<Song> get songs => List.unmodifiable(_songs);

  List<Playlist> get playlists => List.unmodifiable(_playlists);

  List<String> get filters => MusicFilters.values;

  Set<String> get favoriteSongIds => Set.unmodifiable(_favoriteSongIds);

  int get selectedTab => _selectedTab;

  /// Playlist currently opened in the lightweight detail view, if any.
  Playlist? get openedPlaylist => findPlaylistById(_openedPlaylistId);

  void selectTab(int index) {
    if (index < 0 || index > AppTabs.profile || _selectedTab == index) return;

    _selectedTab = index;
    notifyListeners();
  }

  void openPlaylist(String playlistId) {
    if (findPlaylistById(playlistId) == null ||
        _openedPlaylistId == playlistId) {
      return;
    }

    _openedPlaylistId = playlistId;
    notifyListeners();
  }

  void closePlaylist() {
    if (_openedPlaylistId == null) return;

    _openedPlaylistId = null;
    notifyListeners();
  }

  Song? findSongById(String? songId) {
    if (songId == null) return null;

    for (final song in _songs) {
      if (song.id == songId) return song;
    }

    return null;
  }

  Playlist? findPlaylistById(String? playlistId) {
    if (playlistId == null) return null;

    for (final playlist in _playlists) {
      if (playlist.id == playlistId) return playlist;
    }

    return null;
  }

  List<Song> get filteredSongs {
    final query = _searchQuery.trim().toLowerCase();

    // Recently Played must keep history order (most recent first), so it
    // reads from the history list instead of scanning the catalogue.
    final source = _selectedFilter == MusicFilters.recentlyPlayed
        ? recentlyPlayedSongs
        : _songs.where(_matchesFilter).toList();

    if (query.isEmpty) return source;

    return source.where((song) => _matchesQuery(song, query)).toList();
  }

  List<Song> get recentlyPlayedSongs {
    return _recentSongIds.map(findSongById).whereType<Song>().toList();
  }

  List<Song> get favoriteSongs {
    return _songs.where((song) => _favoriteSongIds.contains(song.id)).toList();
  }

  bool isFavorite(String songId) => _favoriteSongIds.contains(songId);

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;

    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(String filter) {
    if (!MusicFilters.values.contains(filter) || _selectedFilter == filter) {
      return;
    }

    _selectedFilter = filter;
    notifyListeners();
  }

  void toggleFavorite(String songId) {
    if (!_favoriteSongIds.remove(songId)) {
      _favoriteSongIds.add(songId);
    }

    notifyListeners();
  }

  void playSong(Song song) {
    _currentSong = song;
    _isPlaying = true;

    _recentSongIds.remove(song.id);
    _recentSongIds.insert(0, song.id);

    notifyListeners();
  }

  void togglePlayPause() {
    if (_currentSong == null) return;

    _isPlaying = !_isPlaying;

    notifyListeners();
  }

  List<Song> getPlaylistSongs(String playlistId) {
    final playlist = findPlaylistById(playlistId);
    if (playlist == null) return const [];

    return playlist.songIds.map(findSongById).whereType<Song>().toList();
  }

  /// Catalogue-level filter. Recently Played is handled separately so it can
  /// preserve history order.
  bool _matchesFilter(Song song) {
    return _selectedFilter != MusicFilters.favorites ||
        _favoriteSongIds.contains(song.id);
  }

  bool _matchesQuery(Song song, String query) {
    bool matches(String? value) =>
        value != null && value.toLowerCase().contains(query);

    return matches(song.title) || matches(song.artist) || matches(song.album);
  }
}
