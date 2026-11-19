class Song {
  final String id;
  final String title;
  final String? artist;
  final String? album;
  final String? genre;
  final String? image;
  final Duration? duration;

  const Song({
    required this.id,
    required this.title,
    this.artist,
    this.album,
    this.genre,
    this.image,
    this.duration,
  });
}
