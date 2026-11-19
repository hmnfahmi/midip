# MiDiP - OpenCode Project Guide

> Project: **MiDiP (MusIc DIgital Player)**
>
> Purpose: Flutter UTS project. Treat this file as the project-specific source of truth when modifying the codebase.
>
> Current design direction: **Editorial Premium**, dark charcoal/green with lime accent.
>
> Target development device: Android Studio Emulator `sdk gphone64 x86 64`, device ID `emulator-5554`, Android 14 / API 34.

---

## 1. Instructions for OpenCode

You are working as a senior Flutter engineer on the existing MiDiP project.

Before changing anything:

1. Inspect the current repository, `pubspec.yaml`, `lib/`, `test/`, and Android configuration.
2. Read this entire `MIDIP_OPENCODE_GUIDE.md`.
3. Preserve working code and existing project conventions where possible.
4. Do not blindly overwrite files. Compare the existing implementation with this specification and make the smallest coherent changes.
5. Do not introduce unnecessary architecture, packages, APIs, databases, authentication, or audio streaming.
6. Do not claim that commands or tests passed unless you actually ran them and observed successful output.
7. If a required file, asset, SDK, or tool is missing, report the exact missing item and provide the next command/action.
8. After changes, run `dart format`, `flutter analyze`, and relevant `flutter test` commands if the Flutter SDK is available in the current environment. Report their actual results.

### Scope

This is a single-screen Flutter UTS application:
- One main Home/Discover screen.
- Local dummy data only.
- No REST API or database.
- No real audio playback or streaming.
- Search, filtering, favorites, song selection, and simulated play/pause must work.
- Provider is the selected state-management solution.
- Use Separation of Concerns, but do not force full Clean Architecture.

The assessment emphasizes UI design/layout (40%) and Flutter widget implementation (25%). Keep the interface polished, consistent, and responsive.

---

## 2. Product identity

- App display name: `MiDiP`
- Full name: `MusIc DIgital Player`
- Dart/Flutter package name: `midip`
- Android application ID: `com.midip.midip` (accepted; it matches the generated Gradle namespace and applicationId). Do not rename it.
- Tagline: `Discover music. Find your rhythm.`

Do not rename the app to MELOVA. MiDiP is the approved product name.

---

## 3. Design system

### Design direction

Editorial Premium:
- Dark, calm, music-focused interface.
- Large album artwork and clear typography.
- Generous whitespace and consistent spacing.
- Avoid a dense clone of Spotify.
- The app should have its own MiDiP identity.

### Colors

Use centralized tokens. Do not scatter hard-coded colors across widgets.

| Token | Hex |
|---|---|
| Background | `#101714` |
| Surface | `#19251F` |
| Elevated surface | `#24332B` |
| Primary accent | `#B9F56B` |
| Primary text | `#F2F5F0` |
| Secondary text | `#9AA89D` |
| Warning | `#E5A85B` |
| Error | `#E36B70` |

### Spacing

Use a consistent 4/8-point spacing scale:

| Token | Value |
|---|---:|
| xs | 4 |
| sm | 8 |
| md | 12 |
| lg | 16 |
| xl | 24 |
| xxl | 32 |
| page horizontal padding | 20 |

### Typography

Use the existing theme typography if already implemented. Suggested sizes:
- Greeting/display: 28 px, bold.
- Featured title: 22 px, bold.
- Section heading: 18 px, semibold.
- Song title: 14-15 px, semibold.
- Artist/album metadata: 12-14 px.
- Small labels: 11-12 px.

Use Inter only if it is already available as a local asset or can be added without creating unnecessary dependency/network requirements. System sans-serif is an acceptable fallback.

---

## 4. Approved music catalogue from user screenshots

Replace the previous generic sample catalogue (M83, JVKE, Tom Odell, etc.) with the tracks below.

Important data rules:
- Track names and artist names must be transcribed as shown. Preserve Japanese characters, punctuation, capitalization, and spelling.
- Do not invent missing artist names, album names, durations, or genres.
- Duration is optional because some screenshot rows do not show a readable duration.
- Album/context is optional. The screenshot's second line sometimes shows `Artist • Album`; split it only when the separator and values are clear.
- Genre is not visible in the screenshots. Do not guess genres. Make `genre` nullable/optional, or use another honest filter such as All / Favorites / Recently Played until genre metadata is supplied.
- Some songs appear more than once in the screenshots. Keep one catalogue entry per unique track ID. In particular, keep `GUM&DROP` only once.
- If a title or artist is partially clipped or unreadable, do not fabricate the missing text. Omit that incomplete row or retain only the clearly readable title with a null/unknown artist.

### Track catalogue

| ID | Title | Artist | Album / context | Duration |
|---|---|---|---|---|
| `song_001` | いますぐ輪廻 - Retry Now | NAKISO | Retry Now | 2:03 |
| `song_002` | Zero Gravity | Vestia Zeta | V/Z | 3:59 |
| `song_003` | RADIO:ON | Vestia Zeta | V/Z | 3:27 |
| `song_004` | ILLIT - NOT CUTE ANYMORE \| Japanese Cover | Lime | — | 2:13 |
| `song_005` | 1% Battery Girl (feat. ChiliChill) | Sān-Z & HOYO-MiX | 1% Battery Girl | Not readable |
| `song_006` | Way 2 U | Ouro Kronii | — | Not readable |
| `song_007` | Sweet My Love | Not readable | — | Not readable |
| `song_008` | I'm Human Too | Ouro Kronii | Way 2 U | 2:50 |
| `song_009` | story time | Hoshimachi Suisei, AZKi, Moona Hoshinova & IRyS | story time | 3:36 |
| `song_010` | GUM&DROP | Hoshimachi Suisei | — | 3:05 |
| `song_011` | The Art of Chasing You (feat. Ade Paloh) | magnolia celebration | Too Shy, Too Blind | 5:06 |
| `song_012` | That Way | Takanashi Kiara | Vogelfrei | Not readable |
| `song_013` | Tiga (feat. Natasya Elvira) | societeit de harmonie | Tiga | Not readable |
| `song_014` | ソワレ | Hoshimachi Suisei | — | 3:54 |
| `song_015` | 月に向かって撃て - Moonshot | Suisei Hoshimachi | — | 3:29 |
| `song_016` | more with u (feat. Megpoid) | isidore. & Megpoid | more with u | 3:45 |
| `song_017` | Astronaut Song | jomm & readyaimfire27 | Astronaut Song | 3:08 |
| `song_018` | Better Luck Next Time (feat. Shiki Miyoshino) | Alohaii | Better Luck Next Time | 4:08 |
| `song_019` | Teka-Teki Hati | Kobo Kanaeru & Vestia Zeta | Teka-Teki Hati | Not readable |
| `song_020` | Anone Soredene meme anime versi Indonesia (Aya Aulya) | Aya Aulya | — | Not readable |
| `song_021` | ある春の恋人 - Spring Lovers | Not fully readable | — | Not readable |
| `song_022` | Lover Girl | Laufey | A Matter of Time | 2:45 |
| `song_023` | インコンプリート - incomplete | RYUSENKEI | incomplete | 2:06 |
| `song_024` | From The Start | Cecilia Immergreen | From The Start | 2:50 |
| `song_025` | [Cover] brave heart - Kaela Kovalskia | Kaela Kovalskia Ch. hololive | — | 4:08 |
| `song_026` | なんもねえ - Nanmonee | Wasureranneyo | — | Not readable |
| `song_027` | Wild Goose Chase | Debnotdebt & Filsummer | — | Not readable |

Notes:
- `Sweet My Love` is visible only partially in the first screenshot; its artist and duration are not readable.
- The artist line for `ある春の恋人 - Spring Lovers` is clipped and should not be guessed.
- The duration for `Way 2 U` is not readable in the supplied screenshot, although the following row `I'm Human Too` shows `Ouro Kronii • Way 2 U` and duration `2:50`. Do not assume that duration belongs to `Way 2 U`.
- The spelling `Suisei Hoshimachi` for `月に向かって撃て - Moonshot` follows the screenshot. Do not silently normalize it.
- `GUM&DROP` is repeated in the screenshots; deduplicate it.
- Do not use the screenshots themselves as album artwork. They are reference screenshots of a track list, not individual cover image assets.

---

## 5. Model requirements

Inspect the existing `Song` model and adapt it with minimal breaking changes.

Recommended fields:

```dart
class Song {
  final String id;
  final String title;
  final String artist;
  final String? album;
  final String? genre;
  final String? image;
  final Duration? duration;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.genre,
    this.image,
    this.duration,
  });
}
```

Implementation notes:
- `duration` must be nullable because some screenshot durations are not readable.
- `genre` must be nullable because genre is not provided by the screenshots.
- `image` must be nullable until a matching individual artwork file is available.
- Keep model immutable (`final` fields and `const` constructor).
- Add a duration formatter in a suitable presentation/helper location, not as duplicated formatting logic in every widget.
- Format known durations as `m:ss`.
- When duration is null, show a neutral placeholder such as `--:--` only if the UI requires a fixed value; otherwise omit the duration.

Playlist model:
- Keep stable playlist IDs.
- Store `songIds`, not duplicated Song objects.
- Ensure every playlist song ID resolves to an existing Song.
- Playlist artwork can be nullable and should have a designed fallback.

---

## 6. Dummy playlists

Use playlists based only on the catalogue, for example:
- `playlist_001`: `MiDiP Favorites`, with a curated subset of known song IDs.
- `playlist_002`: `Hololive & VTuber Mix`, using only tracks whose artist/title clearly indicates the relevant performers.
- `playlist_003`: `Late Night Rotation`, a manually curated mood playlist. Do not claim it is a real album or official playlist.

These are fictional in-app playlists for the UTS demo. Make this clear in source comments if necessary.

Do not include an ID in a playlist unless it exists in the song catalogue.

---

## 7. Artwork and asset handling

The supplied screenshots show a list of songs with small cover thumbnails, but they are not individual, clean cover files. Do not crop the whole screenshot and assign it as every song's artwork.

Preferred approach:
1. Create local asset directories:
   - `assets/images/albums/`
   - `assets/images/playlists/`
   - `assets/images/avatars/`
2. Add individual cover artwork files only when they have been obtained and saved.
3. Use descriptive filenames, preferably based on song IDs, e.g. `song_001.jpg`.
4. Register directories in `pubspec.yaml`.
5. Use `Image.asset` with a robust fallback widget when the asset path is null or the file is unavailable.
6. A missing artwork must never crash the app.
7. Do not download artwork automatically or scrape third-party services without explicit approval.
8. Do not invent a local asset path and assume the file exists.

Fallback artwork should match MiDiP's design system: dark elevated surface, a music-note/disc icon, and restrained lime accent.

For the current implementation, it is acceptable to show a consistent designed placeholder for tracks whose individual cover files are not available.

---

## 8. Provider requirements

Inspect the existing `MusicProvider` and adapt it to the new nullable model fields.

Required state:
- selected filter
- search query
- current song
- is playing
- favorite song IDs (`Set<String>`)
- recently played song IDs (`List<String>`)

Required behavior:
- Search title and artist; optionally album.
- Search must be case-insensitive and trim whitespace.
- Do not search nullable fields without null checks.
- Genre filtering must not invent genre values. If no genre metadata exists, hide/disable genre filters or use honest filters: `All`, `Favorites`, `Recently Played`.
- Favorite toggle must add/remove a song ID exactly once.
- Selecting a song updates current song, sets simulated playing state, and moves the song to the front of recently played.
- Recently played IDs must be deduplicated and must resolve to existing catalogue items.
- Play/Pause only toggles simulated state. Do not claim real audio is playing.
- Playlist resolution must handle invalid IDs safely, rather than throwing an uncaught `firstWhere` exception.
- Keep state mutations inside Provider; widgets should render state and invoke Provider methods.

Avoid unnecessary `notifyListeners()` calls and avoid maintaining duplicate derived state when a getter can calculate it.

---

## 9. Home screen design requirements

Single screen only. Main page is Home/Discover.

Expected hierarchy:

```text
MaterialApp
└── ChangeNotifierProvider<MusicProvider>
    └── MiDiPApp
        └── Scaffold
            ├── Body
            │   └── SafeArea
            │       └── SingleChildScrollView
            │           └── Padding
            │               └── Column
            │                   ├── HomeHeader
            │                   ├── SearchSection
            │                   ├── FilterChips
            │                   ├── FeaturedPlaylist
            │                   ├── RecentlyPlayedSection
            │                   └── RecommendedSection
            └── Bottom area
                ├── MiniPlayer
                └── BottomNavigation
```

Layout rules:
- Reference viewport: 393 × 852 logical pixels.
- Main horizontal padding: 20 px.
- Background: `#101714`.
- Search/mini-player surface: `#19251F`.
- Featured artwork uses `Stack`, image, gradient overlay, and text.
- Recently played uses horizontal `ListView.builder`.
- Recommended section uses a two-column `GridView.builder`, `shrinkWrap: true`, and `NeverScrollableScrollPhysics` when nested inside the main vertical scroll.
- Mini player and bottom navigation stay outside the scrollable body.
- Use `SafeArea`.
- Avoid fixed screen-height assumptions.
- Use `Expanded`/`Flexible` where appropriate.
- Handle long song titles with `maxLines` and `TextOverflow.ellipsis`.
- Use local artwork or fallback placeholders.
- Ensure there is no overflow on narrow screens.

Required Flutter widgets should be visibly and meaningfully used:
`Container`, `Row`, `Column`, `Stack`, `Expanded` or `Flexible`, `ListView` or `GridView`, `Image`, `Card`, and `Text`.

---

## 10. Interactions

Implement these real UI interactions using Provider:
1. Search by title/artist/album.
2. Filter catalogue.
3. Toggle favorite.
4. Select a song.
5. Update mini-player metadata when a song is selected.
6. Simulated Play/Pause.
7. Bottom navigation selection state (single-screen scope; do not create extra pages).

Do not add actual audio playback in this UTS scope.

---

## 11. Android / WSL development environment

The user's development arrangement:
- OpenCode runs inside WSL Ubuntu.
- Flutter and Dart SDKs are installed on Windows only (Flutter 3.47.6 / Dart 3.13.5 stable).
- Android Studio, Android SDK (36.1.0), and the Android Emulator run on Windows.
- Emulator target: `sdk gphone64 x86 64`, device ID `emulator-5554`, Android 14 / API 34.
- Project location: `E:\Kuliah\semester-5\midip`, accessed from WSL as `/mnt/e/Kuliah/semester-5/midip`.

Approved workflow (supersedes all previous Flutter-in-WSL advice):
- OpenCode edits files directly in the WSL-mounted Windows working tree.
- OpenCode invokes the Windows Flutter/Dart SDK from WSL through PowerShell interop using `powershell.exe`.
- `AGENTS.md` is the authoritative operating instruction; it forbids installing a second Flutter SDK in WSL.

This document's earlier suggestion to install a Linux Flutter SDK in WSL and to bridge ADB across the WSL/Windows boundary is **superseded and must not be followed**. In particular:
- Do not install Flutter or Dart inside WSL.
- Do not install Android SDK, platform-tools, ADB, or an emulator inside WSL.
- Do not configure WSL networking or ADB bridging for this project.
- Do not move the project into the Linux filesystem.
- Do not mix Windows and Linux Flutter SDKs in one command workflow.

Command patterns from WSL:

```bash
powershell.exe -NoProfile -Command "Set-Location 'E:\Kuliah\semester-5\midip'; flutter --version"
powershell.exe -NoProfile -Command "Set-Location 'E:\Kuliah\semester-5\midip'; dart format lib test"
powershell.exe -NoProfile -Command "Set-Location 'E:\Kuliah\semester-5\midip'; flutter analyze"
powershell.exe -NoProfile -Command "Set-Location 'E:\Kuliah\semester-5\midip'; flutter test"
```

Running the app on the emulator, building the APK/App Bundle, and visual QA remain manual actions performed by the human developer on Windows near Android Studio. OpenCode must not run `flutter run`, build, or deployment commands and must not claim emulator verification.

---

## 12. Validation and reporting

OpenCode performs static validation only, using the Windows Flutter SDK invoked from WSL through `powershell.exe`:
1. `dart format lib test` (or the applicable project paths).
2. `flutter pub get` if dependencies changed.
3. `flutter analyze`.
4. `flutter test`.

Emulator run, APK/App Bundle build, deployment, and visual QA are manual human actions on Windows and are outside OpenCode's validation scope.

Report:
- Files changed.
- Data records added.
- Any missing artwork.
- Actual analyze/test results.
- Whether emulator deployment was verified.
- Any assumptions or unresolved screenshot transcription.

Do not mark a task complete merely because code was written.

---

## 13. Suggested implementation sequence

Work in small steps and keep the app buildable after each step:

1. Inspect repository and compare it with this guide.
2. Update `Song` model to support nullable album, genre, image, and duration.
3. Replace generic dummy songs with the screenshot catalogue.
4. Deduplicate repeated tracks and validate playlist references.
5. Adapt `MusicProvider` safely to nullable fields and honest filters.
6. Add artwork fallback component.
7. Update Home Screen to show the actual catalogue.
8. Add search, favorite, selection, and simulated play/pause.
9. Add/update unit tests.
10. Run format, analyze, tests, and emulator validation where available.

Start with steps 1-5. Do not redesign the entire UI before the new catalogue and Provider compile and pass tests.
