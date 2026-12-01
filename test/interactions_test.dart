import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midip/core/constants/app_colors.dart';
import 'package:midip/core/theme/app_theme.dart';
import 'package:midip/providers/music_provider.dart';
import 'package:midip/screens/home_screen.dart';
import 'package:midip/widgets/featured_playlist.dart';
import 'package:midip/widgets/mini_player.dart';
import 'package:midip/widgets/track_card.dart';
import 'package:provider/provider.dart';

late MusicProvider provider;

Widget _app() {
  provider = MusicProvider();
  return ChangeNotifierProvider.value(
    value: provider,
    child: MaterialApp(theme: AppTheme.darkTheme, home: const HomeScreen()),
  );
}

Future<void> _pumpHome(
  WidgetTester tester, {
  double width = 393,
  double height = 852,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(_app());
  await tester.pumpAndSettle();
}

Finder get _searchField => find.byType(TextField);

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(_searchField, query);
  await tester.pumpAndSettle();
}

/// Songs currently rendered in the main result grid, in visual order.
/// The Recently Played strip is excluded so both lists never mix.
List<String> _visibleTitles(WidgetTester tester) {
  return tester
      .widgetList<TrackCard>(
        find.descendant(
          of: find.byType(GridView),
          matching: find.byType(TrackCard),
        ),
      )
      .map((card) => card.song.title)
      .toList();
}

Finder _chip(String label) => find.byKey(Key('filter_$label'));

Finder _nav(String label) => find.byKey(Key('nav_$label'));

void main() {
  group('audit: provider state', () {
    test('initial state has no selection and no favorites', () {
      final p = MusicProvider();
      expect(p.selectedFilter, MusicFilters.all);
      expect(p.searchQuery, '');
      expect(p.currentSong, isNull);
      expect(p.isPlaying, isFalse);
      expect(p.favoriteSongIds, isEmpty);
      expect(p.selectedTab, AppTabs.discover);
      expect(p.openedPlaylist, isNull);
    });
  });

  group('search', () {
    testWidgets('finds a song by title and renders only that card', (
      tester,
    ) async {
      await _pumpHome(tester);
      await _search(tester, 'Zero Gravity');

      expect(_visibleTitles(tester), ['Zero Gravity']);
      expect(find.text('1 result'), findsOneWidget);
    });

    testWidgets('finds songs by artist', (tester) async {
      await _pumpHome(tester);
      await _search(tester, 'Vestia Zeta');

      final titles = _visibleTitles(tester);
      expect(titles, containsAll(['Zero Gravity', 'RADIO:ON']));
      expect(titles, isNot(contains('Lover Girl')));
    });

    testWidgets('finds a song by album', (tester) async {
      await _pumpHome(tester);
      await _search(tester, 'Vogelfrei');

      expect(_visibleTitles(tester), ['That Way']);
    });

    testWidgets('search is case-insensitive', (tester) async {
      await _pumpHome(tester);
      await _search(tester, 'lOvEr GiRl');

      expect(_visibleTitles(tester), ['Lover Girl']);
    });

    testWidgets('search survives null artist and album', (tester) async {
      await _pumpHome(tester);
      await _search(tester, 'sweet my love');

      expect(_visibleTitles(tester), ['Sweet My Love']);
      expect(provider.filteredSongs.single.artist, isNull);
    });

    testWidgets('empty query restores the full catalogue', (tester) async {
      await _pumpHome(tester);
      await _search(tester, 'Zero Gravity');
      expect(_visibleTitles(tester).length, 1);

      await _search(tester, '   ');

      expect(find.text('Featured'), findsOneWidget);
      expect(_visibleTitles(tester).length, provider.songs.length);
      expect(provider.searchQuery.trim(), isEmpty);
    });

    testWidgets('unmatched query shows a clear empty state', (tester) async {
      await _pumpHome(tester);
      await _search(tester, 'zzzz');

      expect(_visibleTitles(tester), isEmpty);
      expect(find.text('No matches for "zzzz".'), findsOneWidget);
    });

    testWidgets('search does not mutate the catalogue', (tester) async {
      await _pumpHome(tester);
      final before = provider.songs.length;
      await _search(tester, 'Zero Gravity');

      expect(provider.songs.length, before);
      expect(provider.filteredSongs.length, lessThan(before));
    });

    testWidgets('search combines with the Favorites filter', (tester) async {
      await _pumpHome(tester);
      provider.toggleFavorite('song_002');
      provider.toggleFavorite('song_022');
      await tester.pumpAndSettle();

      await tester.tap(_chip('Favorites'));
      await tester.pumpAndSettle();
      expect(_visibleTitles(tester), ['Zero Gravity', 'Lover Girl']);

      await _search(tester, 'zero');
      expect(_visibleTitles(tester), ['Zero Gravity']);
    });

    testWidgets('search combines with the Recently Played filter', (
      tester,
    ) async {
      await _pumpHome(tester);
      await tester.tap(_chip('Recently Played'));
      await tester.pumpAndSettle();

      await _search(tester, 'gum');
      expect(_visibleTitles(tester), ['GUM&DROP']);

      await _search(tester, 'lover');
      expect(_visibleTitles(tester), ['Lover Girl']);
    });

    testWidgets('search combines with the All filter', (tester) async {
      await _pumpHome(tester);
      await _search(tester, 'radio');

      expect(_visibleTitles(tester), ['RADIO:ON']);
    });

    testWidgets('clear button resets the query', (tester) async {
      await _pumpHome(tester);
      await _search(tester, 'zero');

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();

      expect(provider.searchQuery, '');
      expect(find.text('Featured'), findsOneWidget);
    });
  });

  group('filters', () {
    testWidgets('All displays the complete catalogue', (tester) async {
      await _pumpHome(tester);

      expect(_visibleTitles(tester).length, provider.songs.length);
    });

    testWidgets('Favorites displays only favorited songs', (tester) async {
      await _pumpHome(tester);
      provider.toggleFavorite('song_010');
      await tester.pumpAndSettle();

      await tester.tap(_chip('Favorites'));
      await tester.pumpAndSettle();

      expect(_visibleTitles(tester), ['GUM&DROP']);
      expect(provider.selectedFilter, MusicFilters.favorites);
    });

    testWidgets('Favorites filter updates after un-favoriting', (tester) async {
      await _pumpHome(tester);
      provider.toggleFavorite('song_010');
      await tester.pumpAndSettle();
      await tester.tap(_chip('Favorites'));
      await tester.pumpAndSettle();
      expect(_visibleTitles(tester), ['GUM&DROP']);

      provider.toggleFavorite('song_010');
      await tester.pumpAndSettle();

      expect(_visibleTitles(tester), isEmpty);
      expect(
        find.text('No favorites yet. Tap the heart on any track.'),
        findsOneWidget,
      );
    });

    testWidgets('Recently Played filter shows the recent history', (
      tester,
    ) async {
      await _pumpHome(tester);
      await tester.tap(_chip('Recently Played'));
      await tester.pumpAndSettle();

      expect(
        _visibleTitles(tester),
        provider.recentlyPlayedSongs.map((song) => song.title).toList(),
      );
    });

    testWidgets('Recently Played filter keeps newest-first order', (
      tester,
    ) async {
      await _pumpHome(tester);
      provider
        ..playSong(provider.findSongById('song_001')!)
        ..playSong(provider.findSongById('song_020')!);
      await tester.pumpAndSettle();
      await tester.tap(_chip('Recently Played'));
      await tester.pumpAndSettle();

      expect(
        _visibleTitles(tester),
        provider.recentlyPlayedSongs.map((song) => song.title).toList(),
        reason: 'grid must mirror history order',
      );
      expect(
        _visibleTitles(tester).first,
        'Anone Soredene meme anime versi Indonesia (Aya Aulya)',
      );
    });

    testWidgets('selected filter has visible selected styling', (tester) async {
      await _pumpHome(tester);
      final allChip = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('All').first,
              matching: find.byType(Container),
            )
            .first,
      );
      final favoritesChip = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('Favorites').first,
              matching: find.byType(Container),
            )
            .first,
      );

      expect((allChip.decoration! as BoxDecoration).color, AppColors.primary);
      expect(
        (favoritesChip.decoration! as BoxDecoration).color,
        AppColors.elevated,
      );
    });
  });

  group('song selection', () {
    testWidgets('tapping a card updates current song and mini player', (
      tester,
    ) async {
      await _pumpHome(tester);

      await tester.tap(find.byType(TrackCard).first);
      await tester.pumpAndSettle();

      expect(provider.currentSong, isNotNull);
      expect(provider.isPlaying, isTrue);
      expect(
        find.descendant(
          of: find.byType(MiniPlayer),
          matching: find.text(provider.currentSong!.title),
        ),
        findsOneWidget,
      );
    });

    testWidgets('selecting a song moves it to the front of history', (
      tester,
    ) async {
      await _pumpHome(tester);
      final song = provider.findSongById('song_001')!;

      provider.playSong(song);
      await tester.pumpAndSettle();

      expect(provider.recentlyPlayedSongs.first.id, 'song_001');
    });

    testWidgets('tapping the same song repeatedly does not duplicate', (
      tester,
    ) async {
      await _pumpHome(tester);
      final song = provider.findSongById('song_019')!;

      for (var i = 0; i < 4; i++) {
        provider.playSong(song);
      }
      await tester.pumpAndSettle();

      final ids = provider.recentlyPlayedSongs.map((s) => s.id).toList();
      expect(ids.where((id) => id == 'song_019').length, 1);
      expect(ids.first, 'song_019');
    });

    testWidgets('mini player play/pause toggles simulated playback', (
      tester,
    ) async {
      await _pumpHome(tester);
      provider.playSong(provider.songs.first);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.pause_rounded));
      await tester.pumpAndSettle();
      expect(provider.isPlaying, isFalse);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      await tester.pumpAndSettle();
      expect(provider.isPlaying, isTrue);
    });

    testWidgets('empty mini player cannot toggle playback', (tester) async {
      await _pumpHome(tester);

      final button = tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Icons.play_arrow_rounded),
          matching: find.byType(IconButton),
        ),
      );
      expect(button.onPressed, isNull);
      expect(provider.isPlaying, isFalse);
    });

    testWidgets('favorite heart on a card toggles favorite state', (
      tester,
    ) async {
      await _pumpHome(tester);
      final firstCard = find.byType(TrackCard).first;

      await tester.tap(
        find.descendant(
          of: firstCard,
          matching: find.byIcon(Icons.favorite_outline_rounded),
        ),
      );
      await tester.pumpAndSettle();
      expect(provider.favoriteSongIds.length, 1);

      await tester.tap(
        find.descendant(
          of: firstCard,
          matching: find.byIcon(Icons.favorite_rounded),
        ),
      );
      await tester.pumpAndSettle();
      expect(provider.favoriteSongIds, isEmpty);
    });
  });

  group('playlist', () {
    testWidgets('featured playlist opens its tracks and returns to Discover', (
      tester,
    ) async {
      await _pumpHome(tester);
      final playlist = provider.playlists.first;

      await tester.tap(find.byType(FeaturedPlaylist));
      await tester.pumpAndSettle();

      expect(provider.openedPlaylist?.id, playlist.id);
      expect(
        _visibleTitles(tester).toSet(),
        provider.getPlaylistSongs(playlist.id).map((s) => s.title).toSet(),
      );

      await tester.tap(_nav('Discover'));
      await tester.pumpAndSettle();

      expect(provider.openedPlaylist, isNull);
      expect(find.text('Featured'), findsOneWidget);
    });

    test('unknown playlist IDs resolve safely', () {
      final p = MusicProvider();
      expect(p.getPlaylistSongs('playlist_999'), isEmpty);
      p.openPlaylist('playlist_999');
      expect(p.openedPlaylist, isNull);
    });
  });

  group('bottom navigation', () {
    testWidgets('switching tabs renders the matching content', (tester) async {
      await _pumpHome(tester);

      await tester.tap(_nav('Library'));
      await tester.pumpAndSettle();
      expect(provider.selectedTab, AppTabs.library);
      expect(find.text('Your Library'), findsOneWidget);

      await tester.tap(_nav('Favorites'));
      await tester.pumpAndSettle();
      expect(provider.selectedTab, AppTabs.favorites);
      expect(
        find.text('No favorites yet. Tap the heart on any track.'),
        findsOneWidget,
      );

      await tester.tap(_nav('Profile'));
      await tester.pumpAndSettle();
      expect(provider.selectedTab, AppTabs.profile);
      expect(find.text('Local demo account'), findsOneWidget);
    });

    testWidgets('Favorites tab lists the real favorites', (tester) async {
      await _pumpHome(tester);
      provider.toggleFavorite('song_022');
      await tester.pumpAndSettle();

      await tester.tap(_nav('Favorites'));
      await tester.pumpAndSettle();

      expect(provider.selectedTab, AppTabs.favorites);
      expect(_visibleTitles(tester), ['Lover Girl']);
    });

    testWidgets('Discover returns to the discovery content', (tester) async {
      await _pumpHome(tester);
      await tester.tap(_nav('Library'));
      await tester.pumpAndSettle();

      await tester.tap(_nav('Discover'));
      await tester.pumpAndSettle();

      expect(provider.selectedTab, AppTabs.discover);
      expect(find.text('Featured'), findsOneWidget);
    });

    testWidgets('selected nav item is visually marked', (tester) async {
      await _pumpHome(tester);

      expect(
        find.descendant(
          of: _nav('Discover'),
          matching: find.byIcon(Icons.explore_rounded),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _nav('Library'),
          matching: find.byIcon(Icons.library_music_outlined),
        ),
        findsOneWidget,
      );
      expect(provider.selectedTab, AppTabs.discover);
    });
  });

  group('regression', () {
    testWidgets('vertical scroll works after interacting', (tester) async {
      await _pumpHome(tester);
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(SingleChildScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      expect(position.pixels, greaterThan(0));

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 500),
      );
      await tester.pumpAndSettle();
      expect(position.pixels, 0);

      expect(tester.takeException(), isNull);
    });

    testWidgets('horizontal Recently Played still scrolls', (tester) async {
      await _pumpHome(tester);

      final listFinder = find
          .ancestor(
            of: find.byType(TrackCard).first,
            matching: find.byType(ListView),
          )
          .first;
      final state = tester.state<ScrollableState>(
        find
            .descendant(of: listFinder, matching: find.byType(Scrollable))
            .first,
      );

      expect(state.position.maxScrollExtent, greaterThan(0));
      await tester.drag(listFinder, const Offset(-150, 0));
      await tester.pumpAndSettle();

      expect(state.position.pixels, greaterThan(0));
    });

    testWidgets('no overflow at 320dp after searching', (tester) async {
      await _pumpHome(tester, width: 320, height: 640);
      await _search(tester, 'the');

      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at 320dp in a playlist detail', (tester) async {
      await _pumpHome(tester, width: 320, height: 640);
      provider.openPlaylist('playlist_002');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at 393dp on every tab', (tester) async {
      await _pumpHome(tester);

      for (final label in ['Library', 'Favorites', 'Profile', 'Discover']) {
        await tester.tap(_nav(label));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: label);
      }
    });
  });
}
