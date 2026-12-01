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

void _setViewport(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

ScrollableState _verticalScrollable(WidgetTester tester) {
  return tester.state<ScrollableState>(
    find
        .descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
}

void main() {
  testWidgets('vertical scroll goes down and back up repeatedly', (
    tester,
  ) async {
    _setViewport(tester, 393, 852);
    await tester.pumpWidget(_app());
    await tester.pump();

    final position = _verticalScrollable(tester).position;
    expect(position.pixels, 0);
    expect(position.maxScrollExtent, greaterThan(0));

    for (var cycle = 0; cycle < 3; cycle++) {
      await tester.dragUntilVisible(
        find.text('Recommended'),
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(position.pixels, position.maxScrollExtent);

      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(0, 400),
        2000,
      );
      await tester.pumpAndSettle();
      expect(position.pixels, lessThan(position.maxScrollExtent));

      position.jumpTo(0);
      await tester.pump();
      expect(position.pixels, 0);
    }
  });

  testWidgets('drag gesture scrolls the page up from mid-list', (tester) async {
    _setViewport(tester, 393, 852);
    await tester.pumpWidget(_app());
    await tester.pump();

    final position = _verticalScrollable(tester).position;

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    final afterDown = position.pixels;
    expect(afterDown, greaterThan(0));

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 600));
    await tester.pumpAndSettle();

    expect(position.pixels, lessThan(afterDown));
  });

  testWidgets('dragging over the Recently Played row still scrolls page', (
    tester,
  ) async {
    _setViewport(tester, 393, 852);
    await tester.pumpWidget(_app());
    await tester.pump();

    final position = _verticalScrollable(tester).position;
    final row = find.byType(ListView).at(1);
    expect(row, findsOneWidget);

    await tester.drag(row, const Offset(0, -120));
    await tester.pumpAndSettle();

    expect(position.pixels, greaterThan(0));
  });

  testWidgets('Recently Played still scrolls horizontally', (tester) async {
    _setViewport(tester, 393, 852);
    await tester.pumpWidget(_app());
    await tester.pump();

    final horizontal = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(ListView).at(1),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(horizontal.position.maxScrollExtent, greaterThan(0));

    await tester.drag(find.byType(ListView).at(1), const Offset(-200, 0));
    await tester.pumpAndSettle();

    expect(horizontal.position.pixels, greaterThan(0));
  });

  testWidgets('mini player and navigation stay visible while scrolled', (
    tester,
  ) async {
    _setViewport(tester, 393, 852);
    await tester.pumpWidget(_app());
    await tester.pump();

    _verticalScrollable(tester).position
        .jumpTo(_verticalScrollable(tester).position.maxScrollExtent);
    await tester.pump();

    expect(find.text('Nothing playing'), findsOneWidget);
    expect(find.byKey(const Key('bottom_navigation')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow when scrolled to the end at 320dp width', (
    tester,
  ) async {
    _setViewport(tester, 320, 640);
    await tester.pumpWidget(_app());
    await tester.pump();

    final position = _verticalScrollable(tester).position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
