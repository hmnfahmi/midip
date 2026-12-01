import 'package:flutter_test/flutter_test.dart';
import 'package:midip/widgets/artwork_widget.dart';
import 'package:flutter/material.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('renders fallback disc icon when no path is given', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const ArtworkWidget(size: 64)));

    expect(find.byIcon(Icons.album_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    final box = tester.widget<SizedBox>(
      find
          .descendant(
            of: find.byType(ArtworkWidget),
            matching: find.byType(SizedBox),
          )
          .first,
    );
    expect(box.width, 64);
    expect(box.height, 64);
  });

  testWidgets('renders fallback when the asset path is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const ArtworkWidget(imagePath: 'assets/images/albums/nope.jpg')),
    );
    await tester.pump();

    expect(find.byIcon(Icons.album_outlined), findsOneWidget);
  });

  testWidgets('renders the real asset when the file exists', (tester) async {
    await tester.pumpWidget(
      _wrap(const ArtworkWidget(imagePath: 'assets/images/blank_default.jpg')),
    );
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('passes the semantic label through', (tester) async {
    await tester.pumpWidget(
      _wrap(const ArtworkWidget(semanticLabel: 'Zero Gravity cover')),
    );

    expect(
      tester.getSemantics(find.byType(ArtworkWidget)),
      matchesSemantics(label: 'Zero Gravity cover', isImage: true),
    );
  });
}
