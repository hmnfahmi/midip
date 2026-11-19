import '../../models/playlist.dart';

/// Fictional in-app playlists for the UTS demo. They reference only songs
/// that exist in [songsData] and are not official real-world playlists.
const List<Playlist> playlistsData = [
  Playlist(
    id: 'playlist_001',
    name: 'MiDiP Favorites',
    description: 'A curated selection of tracks from your catalogue.',
    songIds: [
      'song_001',
      'song_002',
      'song_008',
      'song_010',
      'song_014',
      'song_022',
      'song_024',
    ],
  ),
  Playlist(
    id: 'playlist_002',
    name: 'Hololive & VTuber Mix',
    description: 'Tracks from hololive and VTuber performers.',
    songIds: [
      'song_002',
      'song_003',
      'song_006',
      'song_008',
      'song_009',
      'song_010',
      'song_012',
      'song_014',
      'song_015',
      'song_019',
      'song_024',
      'song_025',
    ],
  ),
  Playlist(
    id: 'playlist_003',
    name: 'Late Night Rotation',
    description: 'A manually curated mood playlist for late listening.',
    songIds: [
      'song_001',
      'song_011',
      'song_016',
      'song_017',
      'song_018',
      'song_023',
      'song_026',
      'song_027',
    ],
  ),
];
