/// Formats [duration] as `m:ss` (e.g. `2:03`).
/// Returns `--:--` when the duration is unknown.
String formatDuration(Duration? duration) {
  if (duration == null) return '--:--';

  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds % 60;

  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
