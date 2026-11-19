class Playlist {
  final String id;
  final String name;
  final String description;
  final String? image;
  final List<String> songIds;

  const Playlist({
    required this.id,
    required this.name,
    required this.description,
    this.image,
    required this.songIds,
  });
}
