# MiDiP - OpenCode Project Instructions

This file is the project-level operating guide for OpenCode. Read and follow it before modifying the repository.

## 1. Product and assignment

- Product name: **MiDiP**
- Full name: **MusIc DIgital Player**
- Tagline: **Discover music. Find your rhythm.**
- Framework: Flutter
- Language: Dart
- State management: Provider
- Architecture: Separation of Concerns, kept intentionally lightweight
- Assignment scope: one main screen, local dummy data, no backend/API/database
- Design direction: Editorial Premium
- Primary platform: Android

The UTS rubric prioritizes UI Design & Layouting (40%) and Flutter Widget Implementation (25%). Do not sacrifice visual quality for unnecessary architecture.

## 2. Operating model and environment boundaries

### OpenCode owns

- Repository inspection.
- Project setup and source-code implementation.
- Dart formatting.
- Flutter static analysis.
- Flutter unit/widget tests.
- Fixing code and test failures.
- Reporting missing user-provided assets and manual actions.

### Human developer owns

- Android Studio and Android Emulator.
- Running the application on the emulator.
- Visual QA and interaction QA on the device.
- Android APK/App Bundle builds.
- Final screenshots, demo recording, and submission PDF.

### Environment decision

The intended workflow is:
- OpenCode runs in WSL Ubuntu.
- The canonical project working directory is initially on Windows, e.g. `E:\Kuliah\semester-5\midip`, accessed from WSL as `/mnt/e/Kuliah/semester-5/midip`.
- Flutter SDK and Dart SDK are installed on Windows only.
- Android Studio, Android SDK, ADB, and Android Emulator remain on Windows.
- OpenCode invokes Windows Flutter/Dart commands through WSL interop, normally using `powershell.exe`.
- Do not install a second Flutter SDK in WSL unless the user explicitly changes this decision.
- Do not install Android SDK, ADB, or an emulator in WSL.
- Do not configure ADB bridging or WSL networking for this project.
- Do not move the project between Windows and WSL during routine work.

This arrangement prioritizes one shared working tree and a simple setup. Accessing Windows files from WSL through `/mnt/c` can be slower than native Linux filesystem access. This is an accepted trade-off for this small UTS project. If performance becomes unacceptable, stop and propose a deliberate Git-based two-working-copy workflow; do not silently relocate the project.

### Command policy

From WSL, first inspect that Windows interop is available:

```bash
command -v powershell.exe
```

Use PowerShell to execute Windows Flutter commands. Example (adjust the Windows project path if needed):

```bash
powershell.exe -NoProfile -Command "Set-Location 'E:\Kuliah\semester-5\midip'; flutter --version"
```

For validation:

```bash
powershell.exe -NoProfile -Command "Set-Location 'E:\Kuliah\semester-5\midip'; dart format lib test"
powershell.exe -NoProfile -Command "Set-Location 'E:\Kuliah\semester-5\midip'; flutter analyze"
powershell.exe -NoProfile -Command "Set-Location 'E:\Kuliah\semester-5\midip'; flutter test"
```

If a PowerShell command fails, inspect the exact error. Do not assume Flutter is installed or on PATH. Ask the user to complete the Windows Flutter setup if necessary.

OpenCode MUST NOT run:
- `flutter run`
- `flutter build apk`
- `flutter build appbundle`
- Android Studio commands
- Emulator start/stop commands
- ADB device/deployment commands

Do not claim an emulator run or build was verified. Only the human developer performs those checks.

## 3. OpenCode working rules

Before every task:
1. Read this `AGENTS.md` (OpenCode should load it automatically from the project root).
2. Inspect the relevant existing files before editing.
3. Identify the smallest coherent change set.
4. Explain any ambiguity or missing information before making assumptions that affect user-visible behavior.
5. Preserve existing working code and conventions unless there is a clear reason to change them.

During implementation:
- Work only on the requested phase.
- Do not jump ahead to later roadmap phases.
- Do not redesign unrelated screens/components.
- Do not add packages unless a concrete requirement justifies them.
- Do not add backend, REST API, database, authentication, analytics, or real audio streaming.
- Do not create speculative abstractions or full Clean Architecture layers.
- Do not invent music metadata, artwork paths, genres, durations, or album names.
- Do not overwrite user-provided assets.
- Do not create fake test results or claim commands passed without actual output.
- Keep changes reviewable and explain why each new dependency is needed.

After implementation:
1. Run `dart format` on changed Dart files.
2. Run `flutter analyze`.
3. Run relevant tests, then the full `flutter test` suite when practical.
4. Report actual command outcomes, including failures.
5. List modified/created files.
6. List manual actions required from the user.
7. Stop at the phase boundary and wait for user approval.

## 4. Project identity and design system

### Naming

- Visible application name: `MiDiP`
- Dart project/package name: `midip`
- Android application ID: `com.midip.midip` (accepted; matches the existing Gradle namespace and applicationId)
- Do not rename the product to MELOVA.

Before changing Android package/namespace configuration, inspect the generated project and preserve valid existing configuration.

### Visual direction

Editorial Premium:
- Dark, calm, music-focused interface.
- Large album artwork.
- Strong typographic hierarchy.
- Generous whitespace.
- Consistent spacing.
- Avoid a dense Spotify clone.
- The interface should have its own MiDiP identity.

### Color tokens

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

Centralize colors and spacing. Avoid hard-coded repeated design values inside widgets.

### Spacing

Use a 4/8-point scale:
- xs: 4
- sm: 8
- md: 12
- lg: 16
- xl: 24
- xxl: 32
- page horizontal padding: 20

### UI scope

One Home/Discover screen:
- Header and greeting.
- Search.
- Honest filter controls.
- Featured playlist.
- Recently Played horizontal list.
- Recommended section with two-column grid.
- Persistent mini player.
- Bottom navigation selection state.

The mini player is a simulated UI only. Do not imply real audio is playing.

## 5. Catalogue and data integrity

The authoritative screenshot-transcribed catalogue is maintained in `MIDIP_OPENCODE_GUIDE.md` if that file exists in the repository. Read it before editing models or dummy data.

Rules:
- Preserve exact visible song titles, spelling, punctuation, capitalization, and Japanese characters.
- Use unique stable IDs.
- Deduplicate repeated tracks.
- Do not guess missing artist names, album names, durations, or genres.
- Fields that are not visible/known must be nullable or omitted.
- Do not assign genre labels without user-provided or verified metadata.
- Do not invent artwork file paths and assume the files exist.
- Every playlist song ID must resolve to an existing song.
- Use local dummy data only.

Recommended `Song` fields:
- `id: String`
- `title: String`
- `artist: String?` if artist is not known
- `album: String?`
- `genre: String?`
- `image: String?`
- `duration: Duration?`

Keep models immutable where practical.

Recommended `Playlist` fields:
- `id`
- `name`
- `description`
- `image` (nullable if artwork is unavailable)
- `songIds`

Store playlist references by song ID rather than duplicating Song objects.

## 6. Provider and interaction requirements

Provider is the selected state-management solution.

Required state:
- selected filter
- search query
- current song
- simulated playing state
- favorite song IDs (`Set<String>`)
- recently played song IDs (`List<String>`)

Required behavior:
- Search title, artist, and album, with null-safe checks.
- Search is case-insensitive and trims whitespace.
- Until trustworthy genre metadata exists, do not offer fake genre filtering. Use honest filters such as All, Favorites, and Recently Played.
- Favorite toggle adds/removes each song ID exactly once.
- Selecting a song updates the current song, sets simulated playing state, and moves it to the front of recent history.
- Recently played IDs must be deduplicated and must resolve to existing songs.
- Play/Pause only changes simulated state.
- Playlist lookup handles unknown IDs safely; do not allow uncaught `firstWhere` errors.
- Keep mutations in Provider. Widgets display state and invoke Provider methods.
- Avoid duplicated derived state when a getter can calculate it.
- Notify listeners when observable state changes.

## 7. Artwork asset policy

The user will supply/add artwork manually when OpenCode identifies what is missing.

Required directories:
- `assets/images/albums/`
- `assets/images/playlists/`
- `assets/images/avatars/`

Rules:
- Do not download, scrape, or generate artwork unless the user explicitly asks.
- Do not use the full track-list screenshots as album covers.
- Do not crop the track-list screenshots and reuse those crops as if they were original artwork.
- Use an individual cover file only when it is actually present in the repository.
- Prefer descriptive filenames based on song IDs, e.g. `song_001.jpg`.
- Register asset directories in `pubspec.yaml`.
- Implement a reusable fallback artwork widget: dark elevated surface, music/disc icon, restrained lime accent.
- Missing artwork must never crash the app.
- If artwork is missing, provide a precise asset manifest to the user: expected filename, associated song/playlist, and directory.
- Do not mark assets complete until files actually exist and load.

## 8. Code organization

Use a simple Separation of Concerns structure, adapting to the actual project:

```text
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   └── app_spacing.dart
│   └── theme/
│       └── app_theme.dart
├── models/
│   ├── song.dart
│   └── playlist.dart
├── data/
│   └── dummy/
│       ├── songs_data.dart
│       └── playlists_data.dart
├── providers/
│   └── music_provider.dart
├── screens/
│   └── home_screen.dart
└── widgets/
    ├── home_header.dart
    ├── search_section.dart
    ├── genre_filter.dart
    ├── featured_playlist.dart
    ├── recently_played.dart
    ├── recommended_section.dart
    ├── song_card.dart
    ├── album_card.dart
    ├── artwork_widget.dart
    ├── mini_player.dart
    └── bottom_navigation.dart
```

Do not create every listed file prematurely. Create files when their phase requires them.

## 9. Required Flutter widget coverage

The finished UI must meaningfully use:
- `Container`
- `Row`
- `Column`
- `Stack`
- `Expanded` or `Flexible`
- `ListView` or `GridView`
- `Image`
- `Card`
- `Text`

Suggested usage:
- `Stack` for featured artwork and gradient overlay.
- Horizontal `ListView.builder` for Recently Played.
- Two-column `GridView.builder` for recommendations.
- `Expanded`/`Flexible` for text and player layout.
- `Image` for local artwork, with a safe fallback.
- `Card`/`Container` for playlist and album surfaces.

Avoid nested vertical scrolling. When GridView is inside the main vertical scroll, use `shrinkWrap: true` and `NeverScrollableScrollPhysics()`.

## 10. Responsive and accessibility requirements

- Reference design viewport: 393 × 852 logical pixels.
- Support narrower phone widths without overflow.
- Main horizontal padding: 20 px, reduce to 16 px on very narrow widths if necessary.
- Use `SafeArea`.
- Avoid hard-coded full-screen heights.
- Use `maxLines` and `TextOverflow.ellipsis` for long titles.
- Ensure interactive controls have sensible hit targets and semantic labels.
- Keep text/background contrast readable.
- Mini player and bottom navigation remain outside the main scroll view.

## 11. Roadmap and phase gates

OpenCode must follow these phases in order and must not start a later phase without the user's approval.

### Phase 0 - Environment and repository preflight
- Inspect the project directory and existing files.
- Confirm `AGENTS.md` and project guide exist.
- Check `powershell.exe` interop from WSL.
- Check Windows Flutter/Dart availability through PowerShell.
- Check Git availability and repository status.
- Do not install Flutter in WSL.
- Do not install Android SDK or emulator in WSL.
- Do not create application code until preflight is understood.
- Report blockers and wait for user if Windows Flutter is missing.

### Phase 1 - Create Flutter project foundation
- Create Flutter project named `midip` in the agreed Windows directory if it does not already exist.
- Configure app display name MiDiP and inspect Android application ID.
- Add Provider only.
- Create color, spacing, and theme foundations.
- Create a temporary minimal HomeScreen.
- Register empty asset directories if needed.
- Run formatter, analyzer, and tests through Windows Flutter SDK.
- Do not build APK or run emulator.
- Stop and report.

### Phase 2 - Data layer
- Implement Song and Playlist models.
- Add screenshot-transcribed catalogue.
- Add valid dummy playlists.
- Implement Provider state and methods.
- Add unit tests for search, filters, favorites, recent history, selection, and simulated playback.
- Do not implement full UI.
- Report missing/uncertain metadata.
- Stop and report.

### Phase 3 - Asset integration
- Inspect available artwork files.
- Produce an asset manifest for missing images.
- Wait for user to add artwork if required.
- Implement safe artwork fallback and asset registration.
- Verify asset paths and tests.
- Do not invent or download images.
- Stop and report.

### Phase 4 - Main screen skeleton
- Implement Scaffold, SafeArea, scrolling structure, header, search, and section layout.
- Use design tokens.
- Keep the app buildable.
- Run analysis and tests.
- Stop and report.

### Phase 5 - Content widgets
- Implement featured playlist, Recently Played, and Recommended sections.
- Use local artwork/fallbacks.
- Verify widget composition and responsive constraints.
- Run analysis and tests.
- Stop and report.

### Phase 6 - Interactions
- Connect search, filters, favorites, song selection, mini player, and bottom navigation state to Provider.
- Add widget/provider tests where useful.
- Run analysis and tests.
- Stop and report.

### Phase 7 - Polish and handoff
- Review consistency, overflow risks, empty states, missing assets, and accessibility.
- Remove unused code/imports.
- Run format, analyze, and full tests.
- Provide a manual Android emulator QA checklist.
- Do not build or deploy.
- Stop and report.

## 12. Validation commands and reporting

Use the Windows Flutter SDK through PowerShell interop from WSL.

Typical commands (adjust project path if needed):

```bash
powershell.exe -NoProfile -Command "Set-Location 'E:\Kuliah\semester-5\midip'; dart format lib test"
powershell.exe -NoProfile -Command "Set-Location 'E:\Kuliah\semester-5\midip'; flutter analyze"
powershell.exe -NoProfile -Command "Set-Location 'E:\Kuliah\semester-5\midip'; flutter test"
```

If the project does not yet exist, Phase 0 must establish the actual path before using these commands.

Do not run Android build or deployment commands.

Every phase report must include:
1. Summary of completed work.
2. Files created/modified.
3. Commands actually executed and their real outcomes.
4. Tests added and results.
5. Missing assets or manual user actions.
6. Known limitations and unresolved questions.
7. Confirmation that no later phase was started.

Never claim success without command output. If a command could not run, state why.

## 13. Current task discipline

The user's next prompt determines the active phase. Work only on that phase.

If asked to inspect, inspect only.
If asked to set up, set up only.
If asked to implement the Data Layer, do not redesign the UI.
If artwork is missing, report the exact files the user must provide and wait.

Do not continue autonomously into the next phase. Always stop at the phase boundary and await the user's review and approval.
