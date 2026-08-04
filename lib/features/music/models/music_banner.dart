class MusicBanner {
  const MusicBanner({
    required this.id,
    required this.imageUrl,
    this.title = '',
    this.subtitle = '',
    this.buttonText = '',
    this.destinationUrl = '',
  });

  final int id;
  final String imageUrl;
  final String title;
  final String subtitle;
  final String buttonText;
  final String destinationUrl;

  factory MusicBanner.fromJson(Map<String, dynamic> json) {
    return MusicBanner(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      imageUrl: '${json['image_url'] ?? ''}',
      title: '${json['title'] ?? ''}',
      subtitle: '${json['subtitle'] ?? ''}',
      buttonText: '${json['button_text'] ?? ''}',
      destinationUrl: '${json['destination_url'] ?? ''}',
    );
  }
}
