class MusicGenre {
  final int id;
  final String name;
  final String slug;
  const MusicGenre({required this.id, required this.name, required this.slug});
  factory MusicGenre.fromJson(Map<String, dynamic> j) => MusicGenre(
    id: int.tryParse('${j['id'] ?? 0}') ?? 0,
    name: '${j['name'] ?? ''}',
    slug: '${j['slug'] ?? ''}',
  );
}
