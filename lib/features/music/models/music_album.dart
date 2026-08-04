import '../utils/music_media_url.dart';
class MusicAlbum {
  final int id;
  final String title;
  final String type;
  final String artworkUrl;
  final String artistName;
  final String artistUserId;
  final int trackCount;
  final int streams;
  final int uniqueListeners;
  final int saves;
  final int position;
  final double score;
  final int? previousPosition;
  final int? movement;
  final String movementStatus;

  const MusicAlbum({
    required this.id,
    required this.title,
    required this.type,
    required this.artworkUrl,
    required this.artistName,
    required this.artistUserId,
    this.trackCount = 0,
    this.streams = 0,
    this.uniqueListeners = 0,
    this.saves = 0,
    this.position = 0,
    this.score = 0,
    this.previousPosition,
    this.movement,
    this.movementStatus = 'new',
  });

  factory MusicAlbum.fromJson(Map<String, dynamic> json) {
    final artist = json['artist'] is Map
        ? Map<String, dynamic>.from(json['artist'] as Map)
        : <String, dynamic>{};

    return MusicAlbum(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      title: '${json['title'] ?? 'Untitled'}',
      type: '${json['release_type'] ?? json['type'] ?? 'album'}',
      artworkUrl: musicMediaUrl(firstNonEmpty([
        json['artwork_url'],
        json['cover_url'],
        json['cover'],
        json['image_url'],
        json['image'],
      ])),
      artistName:
          '${artist['stage_name'] ?? artist['display_name'] ?? json['artist_name'] ?? 'Unknown artist'}',
      artistUserId:
          '${artist['user_id'] ?? artist['social_user_id'] ?? json['artist_user_id'] ?? ''}',
      trackCount:
          int.tryParse('${json['track_count'] ?? json['tracks_count'] ?? 0}') ??
          0,
      streams: int.tryParse('${json['streams'] ?? 0}') ?? 0,
      uniqueListeners: int.tryParse('${json['unique_listeners'] ?? 0}') ?? 0,
      saves: int.tryParse('${json['saves'] ?? 0}') ?? 0,
      position: int.tryParse('${json['position'] ?? 0}') ?? 0,
      score: double.tryParse('${json['score'] ?? 0}') ?? 0,
      previousPosition: json['previous_position'] == null ? null : int.tryParse('${json['previous_position']}'),
      movement: json['movement'] == null ? null : int.tryParse('${json['movement']}'),
      movementStatus: '${json['movement_status'] ?? 'new'}',
    );
  }
}
