import '../utils/music_media_url.dart';
class MusicTrack {
  final int id;
  final String title;
  final String artistName;
  final String artistUserId;
  final String artworkUrl;
  final String audioUrl;
  final String? albumTitle;
  final int streamCount;
  final int uniqueListeners;
  final int position;
  final double score;
  final int? previousPosition;
  final int? movement;
  final String movementStatus;
  final bool isLiked;
  final String lyrics;
  final bool isExplicit;

  const MusicTrack({
    required this.id,
    required this.title,
    required this.artistName,
    required this.artistUserId,
    required this.artworkUrl,
    required this.audioUrl,
    this.albumTitle,
    this.streamCount = 0,
    this.uniqueListeners = 0,
    this.position = 0,
    this.score = 0,
    this.previousPosition,
    this.movement,
    this.movementStatus = 'new',
    this.isLiked = false,
    this.lyrics = '',
    this.isExplicit = false,
  });

  factory MusicTrack.fromJson(Map<String, dynamic> json) {
    final artist = json['artist'] is Map
        ? Map<String, dynamic>.from(json['artist'] as Map)
        : <String, dynamic>{};
    final album = json['album'] is Map
        ? Map<String, dynamic>.from(json['album'] as Map)
        : <String, dynamic>{};

    return MusicTrack(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      title: '${json['title'] ?? 'Untitled'}',
      artistName:
          '${artist['stage_name'] ?? artist['display_name'] ?? json['artist_name'] ?? 'Unknown artist'}',
      artistUserId:
          '${artist['user_id'] ?? artist['social_user_id'] ?? json['artist_user_id'] ?? ''}',
      artworkUrl: musicMediaUrl(firstNonEmpty([
        json['artwork_url'],
        json['cover_url'],
        json['cover'],
        json['image_url'],
        json['image'],
      ])),
      audioUrl: musicMediaUrl(firstNonEmpty([
        json['stream_url'],
        json['audio_url'],
        json['audio_path'],
        json['music'],
      ])),
      albumTitle:
          album['title']?.toString() ??
          json['album_name']?.toString() ??
          json['album_title']?.toString(),
      streamCount:
          int.tryParse('${json['streams'] ?? json['stream_count'] ?? 0}') ?? 0,
      uniqueListeners: int.tryParse('${json['unique_listeners'] ?? 0}') ?? 0,
      position: int.tryParse('${json['position'] ?? 0}') ?? 0,
      score: double.tryParse('${json['score'] ?? 0}') ?? 0,
      previousPosition: json['previous_position'] == null ? null : int.tryParse('${json['previous_position']}'),
      movement: json['movement'] == null ? null : int.tryParse('${json['movement']}'),
      movementStatus: '${json['movement_status'] ?? 'new'}',
      isLiked: json['is_liked'] == true || json['is_liked'] == 1,
      lyrics: '${json['lyrics'] ?? ''}',
      isExplicit: json['is_explicit'] == true || json['is_explicit'] == 1,
    );
  }

  MusicTrack copyWith({bool? isLiked, int? streamCount}) {
    return MusicTrack(
      id: id,
      title: title,
      artistName: artistName,
      artistUserId: artistUserId,
      artworkUrl: artworkUrl,
      audioUrl: audioUrl,
      albumTitle: albumTitle,
      streamCount: streamCount ?? this.streamCount,
      uniqueListeners: uniqueListeners,
      position: position,
      score: score,
      previousPosition: previousPosition,
      movement: movement,
      movementStatus: movementStatus,
      isLiked: isLiked ?? this.isLiked,
      lyrics: lyrics,
      isExplicit: isExplicit,
    );
  }
}
