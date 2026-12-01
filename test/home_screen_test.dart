import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midip/core/theme/app_theme.dart';
import 'package:midip/providers/music_provider.dart';
import 'package:midip/screens/home_screen.dart';
import 'package:provider/provider.dart';

Widget _app() {
  return ChangeNotifierProvider(
    create: (_) => MusicProvider(),
    child: MaterialApp(theme: AppTheme.darkTheme, home: const HomeScreen()),
  );
}

void main() {
  testWidgets('renders the main sections on a 393x852 viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pump();

    expect(find.text('MiDiP'), findsOneWidget);
    expect(find.text('Search songs, artists, albums'), findsOneWidget);
    expect(find.text('Featured'), findsOneWidget);
    expect(find.text('Recently Played'), findsWidgets);
    expect(find.text('Recommended'), findsOneWidget);
    expect(find.byKey(const Key('bottom_navigation')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not overflow on a narrow 320px viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('mini player shows the empty state before selection', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pump();

    expect(find.text('Nothing playing'), findsOneWidget);
    expect(find.text('Tap a track to start'), findsOneWidget);
  });

  testWidgets('mini player play control toggles simulated state', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pump();

    final provider = Provider.of<MusicProvider>(
      tester.element(find.byType(HomeScreen)),
      listen: false,
    );
    provider.playSong(provider.songs.first);
    await tester.pump();

    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pump();

    expect(provider.isPlaying, isFalse);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });

  testWidgets('bottom navigation renders all four destinations', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pump();

    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Favorites'), findsWidgets);
    expect(find.text('Profile'), findsOneWidget);
  });
}
