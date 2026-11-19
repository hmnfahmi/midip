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

class MusicProvider extends ChangeNotifier {
  final List<Song> _songs = songsData;
  final List<Playlist> _playlists = playlistsData;

  String _selectedFilter = MusicFilters.all;
  String _searchQuery = '';

  Song? _currentSong;
  bool _isPlaying = false;

  final Set<String> _favoriteSongIds = {};

  final List<String> _recentSongIds = ['song_002', 'song_010', 'song_022'];

  String get selectedFilter => _selectedFilter;

  String get searchQuery => _searchQuery;

  Song? get currentSong => _currentSong;

  bool get isPlaying => _isPlaying;

  List<Song> get songs => List.unmodifiable(_songs);

  List<Playlist> get playlists => List.unmodifiable(_playlists);

  List<String> get filters => MusicFilters.values;

  Set<String> get favoriteSongIds => Set.unmodifiable(_favoriteSongIds);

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

    return _songs.where((song) {
      if (!_matchesFilter(song)) return false;
      if (query.isEmpty) return true;

      return _matchesQuery(song, query);
    }).toList();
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

  bool _matchesFilter(Song song) {
    switch (_selectedFilter) {
      case MusicFilters.favorites:
        return _favoriteSongIds.contains(song.id);
      case MusicFilters.recentlyPlayed:
        return _recentSongIds.contains(song.id);
      default:
        return true;
    }
  }

  bool _matchesQuery(Song song, String query) {
    bool matches(String? value) =>
        value != null && value.toLowerCase().contains(query);

    return matches(song.title) || matches(song.artist) || matches(song.album);
  }
}
