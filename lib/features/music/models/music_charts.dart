import '../utils/music_media_url.dart';
import 'music_album.dart';
import 'music_track.dart';

class MusicChartArtist {
  final int id;
  final String userId;
  final String stageName;
  final String imageUrl;
  final int streams;
  final int uniqueListeners;
  final int followers;
  final double score;
  final int position;
  final int? previousPosition;
  final int? movement;
  final String movementStatus;

  const MusicChartArtist({
    required this.id,
    required this.userId,
    required this.stageName,
    required this.imageUrl,
    required this.streams,
    required this.uniqueListeners,
    required this.followers,
    required this.score,
    required this.position,
    this.previousPosition,
    this.movement,
    this.movementStatus = 'new',
  });

  factory MusicChartArtist.fromJson(Map<String, dynamic> json) {
    return MusicChartArtist(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      userId: '${json['user_id'] ?? ''}',
      stageName:
          '${json['stage_name'] ?? json['artist_name'] ?? 'Unknown artist'}',
      imageUrl: musicMediaUrl(firstNonEmpty([
        json['user_image'],
        json['image_url'],
        json['image'],
        json['profile_img'],
        json['profile_image'],
        json['avatar_url'],
        json['avatar'],
      ])),
      streams: int.tryParse('${json['streams'] ?? 0}') ?? 0,
      uniqueListeners: int.tryParse('${json['unique_listeners'] ?? 0}') ?? 0,
      followers: int.tryParse('${json['followers'] ?? 0}') ?? 0,
      score: double.tryParse('${json['score'] ?? 0}') ?? 0,
      position: int.tryParse('${json['position'] ?? 0}') ?? 0,
      previousPosition: json['previous_position'] == null ? null : int.tryParse('${json['previous_position']}'),
      movement: json['movement'] == null ? null : int.tryParse('${json['movement']}'),
      movementStatus: '${json['movement_status'] ?? 'new'}',
    );
  }
}

class MusicChartPlaylist {
  final int id;
  final String title;
  final String coverUrl;
  final int trackCount;
  final int streams;
  final int playlistPlays;
  final int saves;
  final int followers;
  final double score;
  final int position;
  final int? previousPosition;
  final int? movement;
  final String movementStatus;

  const MusicChartPlaylist({
    required this.id,
    required this.title,
    required this.coverUrl,
    required this.trackCount,
    required this.streams,
    required this.playlistPlays,
    required this.saves,
    required this.followers,
    required this.score,
    required this.position,
    this.previousPosition,
    this.movement,
    this.movementStatus = 'new',
  });

  factory MusicChartPlaylist.fromJson(Map<String, dynamic> json) {
    return MusicChartPlaylist(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      title: '${json['title'] ?? 'Untitled playlist'}',
      coverUrl: musicMediaUrl(firstNonEmpty([
        json['cover_url'],
        json['cover'],
        json['image_url'],
        json['image'],
      ])),
      trackCount: int.tryParse('${json['track_count'] ?? 0}') ?? 0,
      streams: int.tryParse('${json['streams'] ?? 0}') ?? 0,
      playlistPlays: int.tryParse('${json['playlist_plays'] ?? 0}') ?? 0,
      saves: int.tryParse('${json['saves'] ?? 0}') ?? 0,
      followers: int.tryParse('${json['followers'] ?? 0}') ?? 0,
      score: double.tryParse('${json['score'] ?? 0}') ?? 0,
      position: int.tryParse('${json['position'] ?? 0}') ?? 0,
      previousPosition: json['previous_position'] == null ? null : int.tryParse('${json['previous_position']}'),
      movement: json['movement'] == null ? null : int.tryParse('${json['movement']}'),
      movementStatus: '${json['movement_status'] ?? 'new'}',
    );
  }
}

class MusicChartsBundle {
  final String scope;
  final String? countryIso;
  final String countryName;
  final String period;
  final List<MusicTrack> songs;
  final List<MusicAlbum> albums;
  final List<MusicChartPlaylist> playlists;
  final List<MusicChartArtist> artists;

  const MusicChartsBundle({
    required this.scope,
    required this.countryIso,
    required this.countryName,
    required this.period,
    required this.songs,
    required this.albums,
    required this.playlists,
    required this.artists,
  });

  factory MusicChartsBundle.empty({
    String countryName = 'Worldwide',
    String period = 'weekly',
  }) {
    return MusicChartsBundle(
      scope: 'worldwide',
      countryIso: null,
      countryName: countryName,
      period: period,
      songs: const [],
      albums: const [],
      playlists: const [],
      artists: const [],
    );
  }

  factory MusicChartsBundle.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final data = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : <String, dynamic>{};

    List<Map<String, dynamic>> maps(dynamic value) {
      if (value is! List) return const [];
      return value
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return MusicChartsBundle(
      scope: '${json['scope'] ?? 'worldwide'}',
      countryIso: json['country_iso']?.toString(),
      countryName: '${json['country_name'] ?? 'Worldwide'}',
      period: '${json['period'] ?? 'weekly'}',
      songs: maps(data['top_songs']).map(MusicTrack.fromJson).toList(),
      albums: maps(data['top_albums']).map(MusicAlbum.fromJson).toList(),
      playlists: maps(
        data['top_playlists'],
      ).map(MusicChartPlaylist.fromJson).toList(),
      artists: maps(
        data['top_artists'],
      ).map(MusicChartArtist.fromJson).toList(),
    );
  }
}
