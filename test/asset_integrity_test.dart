import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midip/data/dummy/playlists_data.dart';
import 'package:midip/data/dummy/songs_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every referenced artwork path points to a registered asset', () async {
    final bundle = rootBundle;
    final manifest = await AssetManifest.loadFromAssetBundle(bundle);
    final assets = manifest.listAssets().toSet();

    final referenced = <String>{
      for (final song in songsData)
        if (song.image != null) song.image!,
      for (final playlist in playlistsData)
        if (playlist.image != null) playlist.image!,
    };

    for (final path in referenced) {
      expect(assets, contains(path), reason: 'missing or unregistered: $path');
    }
  });
}
