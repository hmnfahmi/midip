import 'package:flutter_test/flutter_test.dart';
import 'package:midip/data/dummy/playlists_data.dart';
import 'package:midip/data/dummy/songs_data.dart';
import 'package:midip/providers/music_provider.dart';

void main() {
  late MusicProvider provider;

  setUp(() {
    provider = MusicProvider();
  });

  group('catalogue', () {
    test('contains the full transcribed catalogue', () {
      expect(provider.songs.length, 27);
    });

    test('song IDs are unique', () {
      final ids = songsData.map((song) => song.id).toSet();
      expect(ids.length, songsData.length);
    });

    test('no duplicate title and artist pairs', () {
      final keys = songsData
          .map((song) => '${song.title}|${song.artist}')
          .toSet();
      expect(keys.length, songsData.length);
    });
  });

  group('search', () {
    test('finds song by title', () {
      provider.setSearchQuery('Zero Gravity');

      expect(provider.filteredSongs.single.id, 'song_002');
    });

    test('finds songs by artist', () {
      provider.setSearchQuery('Vestia Zeta');

      expect(
        provider.filteredSongs.map((song) => song.id),
        containsAll(['song_002', 'song_003']),
      );
    });

    test('finds song by album', () {
      provider.setSearchQuery('Vogelfrei');

      expect(provider.filteredSongs.single.id, 'song_012');
    });

    test('empty search returns the full catalogue', () {
      provider.setSearchQuery('   ');

      expect(provider.filteredSongs.length, songsData.length);
    });

    test('search is case-insensitive and trimmed', () {
      provider.setSearchQuery('  lOvEr gIrL  ');

      expect(provider.filteredSongs.single.id, 'song_022');
    });

    test('search never fails on null artist or album', () {
      provider.setSearchQuery('Sweet My Love');

      expect(provider.filteredSongs.single.id, 'song_007');
    });

    test('unknown query returns no songs', () {
      provider.setSearchQuery('zzzzz');

      expect(provider.filteredSongs, isEmpty);
    });
  });

  group('filters', () {
    test('All filter exposes the full catalogue', () {
      expect(provider.selectedFilter, MusicFilters.all);
      expect(provider.filteredSongs.length, songsData.length);
    });

    test('Favorites filter only exposes favorited songs', () {
      provider.toggleFavorite('song_001');
      provider.setFilter(MusicFilters.favorites);

      expect(provider.filteredSongs.single.id, 'song_001');
    });

    test('Favorites filter is empty when nothing is favorited', () {
      provider.setFilter(MusicFilters.favorites);

      expect(provider.filteredSongs, isEmpty);
    });

    test('Recently Played filter only exposes recent songs', () {
      provider.setFilter(MusicFilters.recentlyPlayed);

      final ids = provider.filteredSongs.map((song) => song.id).toSet();
      expect(ids, provider.recentlyPlayedSongs.map((song) => song.id).toSet());
    });

    test('unknown filter is ignored', () {
      provider.setFilter('Jazz');

      expect(provider.selectedFilter, MusicFilters.all);
    });
  });

  group('favorites', () {
    test('toggle adds then removes a song ID exactly once', () {
      const id = 'song_010';

      provider.toggleFavorite(id);
      expect(provider.isFavorite(id), isTrue);
      expect(provider.favoriteSongs.single.id, id);

      provider.toggleFavorite(id);
      expect(provider.isFavorite(id), isFalse);
      expect(provider.favoriteSongs, isEmpty);
    });

    test('toggling twice leaves the set unchanged', () {
      provider
        ..toggleFavorite('song_001')
        ..toggleFavorite('song_001')
        ..toggleFavorite('song_002');

      expect(provider.favoriteSongIds, {'song_002'});
    });
  });

  group('recently played', () {
    test('initial history resolves to catalogue songs', () {
      expect(provider.recentlyPlayedSongs.length, 3);
      for (final song in provider.recentlyPlayedSongs) {
        expect(songsData.map((s) => s.id), contains(song.id));
      }
    });

    test('playing a song moves it to the front', () {
      final song = provider.findSongById('song_001')!;
      provider.playSong(song);

      expect(provider.recentlyPlayedSongs.first.id, 'song_001');
    });

    test('replaying a song deduplicates history', () {
      provider
        ..playSong(provider.findSongById('song_002')!)
        ..playSong(provider.findSongById('song_010')!)
        ..playSong(provider.findSongById('song_002')!);

      final ids = provider.recentlyPlayedSongs.map((song) => song.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids.first, 'song_002');
    });
  });

  group('selection and playback', () {
    test('no song is selected initially and playback is paused', () {
      expect(provider.currentSong, isNull);
      expect(provider.isPlaying, isFalse);
    });

    test('playing a song sets it as current and playing', () {
      final song = provider.songs.first;
      provider.playSong(song);

      expect(provider.currentSong?.id, song.id);
      expect(provider.isPlaying, isTrue);
    });

    test('play/pause only toggles simulated state', () {
      provider
        ..playSong(provider.songs.first)
        ..togglePlayPause();
      expect(provider.isPlaying, isFalse);

      provider.togglePlayPause();
      expect(provider.isPlaying, isTrue);
    });

    test('play/pause is a no-op without a current song', () {
      provider.togglePlayPause();

      expect(provider.isPlaying, isFalse);
    });

    test('notifies listeners on state change', () {
      var notifications = 0;
      provider.addListener(() => notifications++);

      provider
        ..setSearchQuery('story')
        ..setFilter(MusicFilters.favorites)
        ..toggleFavorite('song_009')
        ..playSong(provider.findSongById('song_009')!)
        ..togglePlayPause();

      expect(notifications, 5);
    });
  });

  group('playlists', () {
    test('every playlist song ID resolves to a catalogue song', () {
      final songIds = songsData.map((song) => song.id).toSet();

      for (final playlist in playlistsData) {
        for (final id in playlist.songIds) {
          expect(songIds, contains(id), reason: '${playlist.id} -> $id');
        }
      }
    });

    test('playlist IDs are stable and unique', () {
      final ids = playlistsData.map((playlist) => playlist.id).toSet();
      expect(ids.length, playlistsData.length);
    });

    test('getPlaylistSongs resolves a known playlist', () {
      final songs = provider.getPlaylistSongs('playlist_001');

      expect(songs.length, playlistsData.first.songIds.length);
      expect(songs.first.id, playlistsData.first.songIds.first);
    });

    test('unknown playlist ID returns an empty list instead of throwing', () {
      expect(provider.getPlaylistSongs('playlist_999'), isEmpty);
    });

    test('findSongById handles unknown IDs', () {
      expect(provider.findSongById('song_999'), isNull);
      expect(provider.findSongById(null), isNull);
    });
  });
}
