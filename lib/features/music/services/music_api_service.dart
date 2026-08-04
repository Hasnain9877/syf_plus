import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/upload/upload_service.dart';

import '../../../localization/localization_service.dart';
import '../../../utils/constant.dart';
import '../models/music_album.dart';
import '../models/music_charts.dart';
import '../models/music_genre.dart';
import '../models/music_track.dart';

class MusicApiService {
  MusicApiService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  String get _baseUrl => Constant.baseurl;

  Options get _options => Options(
    headers: {
      'Accept': 'application/json',
      'X-Social-User-Id': Constant.userID ?? '',
      'X-Social-User-Name': Constant.fullName ?? '',
      'X-Social-User-Image': Constant.userImage ?? '',
      if ((Constant.webToken ?? '').isNotEmpty)
        'Authorization': 'Bearer ${Constant.webToken}',
    },
  );

  Future<Map<String, dynamic>> home() async {
    final response = await _dio.get('${_baseUrl}music/home', options: _options);
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<MusicChartsBundle> charts({
    bool worldwide = false,
    String period = 'weekly',
    int? genreId,
    int limit = 10,
  }) async {
    final locale = AppLocalizationService.instance;
    final query = <String, dynamic>{
      'period': period,
      'limit': limit,
      if (genreId != null) 'genre_id': genreId,
      if (worldwide)
        'scope': 'worldwide'
      else ...{
        'country_iso': locale.countryIso,
        if ((Constant.userID ?? '').isNotEmpty) 'user_id': Constant.userID,
      },
    };

    final response = await _dio.get(
      '${_baseUrl}music/charts',
      queryParameters: query,
      options: _options,
    );

    return MusicChartsBundle.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<List<dynamic>> chartSection({
    required String type,
    bool worldwide = false,
    String period = 'weekly',
    int? genreId,
    int limit = 100,
  }) async {
    final locale = AppLocalizationService.instance;
    final response = await _dio.get(
      '${_baseUrl}music/charts/$type',
      queryParameters: {
        'period': period,
        'limit': limit,
        if (genreId != null) 'genre_id': genreId,
        if (worldwide)
          'scope': 'worldwide'
        else ...{
          'country_iso': locale.countryIso,
          if ((Constant.userID ?? '').isNotEmpty) 'user_id': Constant.userID,
        },
      },
      options: _options,
    );

    final body = Map<String, dynamic>.from(response.data as Map);
    return body['data'] is List ? body['data'] as List : const [];
  }

  Future<List<MusicTrack>> search(String query) async {
    final response = await _dio.get(
      '${_baseUrl}music/search',
      queryParameters: {'q': query},
      options: _options,
    );
    return tracks(response.data['tracks']);
  }

  Future<List<MusicTrack>> genre(int id) async {
    final response = await _dio.get('${_baseUrl}genres/$id', options: _options);
    return tracks(response.data['tracks']);
  }

  Future<Map<String, dynamic>> album(int id) async {
    final response = await _dio.get('${_baseUrl}music/albums/$id', options: _options);
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> playlist(int id) async {
    final response = await _dio.get(
      '${_baseUrl}music/playlists/$id',
      options: _options,
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> artistDashboard() async {
    final response = await _dio.get(
      '${_baseUrl}artist/dashboard',
      options: _options,
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    return body['data'] is Map
        ? Map<String, dynamic>.from(body['data'] as Map)
        : body;
  }

  Future<List<Map<String, dynamic>>> artistTracks() async {
    final response = await _dio.get(
      '${_baseUrl}artist/tracks',
      options: _options,
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    final data = body['data'];
    final rows = data is Map ? data['data'] : data;
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> deleteArtistTrack(int id) async {
    await _dio.delete('${_baseUrl}artist/tracks/$id', options: _options);
  }

  Future<void> registerStream(int id) async {
    await _dio.post(
      '${_baseUrl}tracks/$id/stream',
      data: {
        'country_iso': AppLocalizationService.instance.countryIso,
        'user_id': Constant.userID,
      },
      options: _options,
    );
  }

  Future<bool> toggleLike(int id, bool liked) async {
    final response = await _dio.post(
      '${_baseUrl}music/tracks/$id/like',
      options: _options,
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    return body['liked'] == true || body['liked'] == 1;
  }

  Future<void> recordPlayback({
    required int trackId,
    int positionSeconds = 0,
    int durationSeconds = 0,
    bool completed = false,
    bool skipped = false,
  }) async {
    await _dio.post(
      '${_baseUrl}music/play',
      data: {
        'track_id': trackId,
        'position_seconds': positionSeconds,
        'duration_seconds': durationSeconds,
        'completed': completed,
        'skipped': skipped,
        'country_iso': AppLocalizationService.instance.countryIso,
        'user_id': Constant.userID,
      },
      options: _options,
    );
  }

  Future<Map<String, dynamic>> library() async {
    final response = await _dio.get(
      '${_baseUrl}music/library',
      options: _options,
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<void> createPlaylist(String name) async {
    await _dio.post(
      '${_baseUrl}music/playlists',
      data: {'name': name, 'is_public': true},
      options: _options,
    );
  }

  Future<void> addToPlaylist(int playlistId, int trackId) async {
    await _dio.post(
      '${_baseUrl}music/playlists/$playlistId/tracks',
      data: {'track_id': trackId},
      options: _options,
    );
  }

  Future<void> recordPlaylistEvent({
    required int playlistId,
    required String eventType,
  }) async {
    await _dio.post(
      '${_baseUrl}music/playlist-event',
      data: {
        'playlist_id': playlistId,
        'user_id': Constant.userID,
        'country_iso': AppLocalizationService.instance.countryIso,
        'event_type': eventType,
      },
      options: _options,
    );
  }

  Future<void> recordAlbumEvent({
    required int albumId,
    required String eventType,
  }) async {
    await _dio.post(
      '${_baseUrl}music/album-event',
      data: {
        'album_id': albumId,
        'user_id': Constant.userID,
        'country_iso': AppLocalizationService.instance.countryIso,
        'event_type': eventType,
      },
      options: _options,
    );
  }

  Future<void> createAlbum({
    required String title,
    required String type,
    File? artwork,
    String? description,
    DateTime? releaseAt,
    ProgressCallback? onProgress,
  }) async {
    if (artwork == null) {
      await _dio.post(
        '${_baseUrl}artist/albums',
        data: {
          'title': title,
          'release_type': type,
          'description': description ?? '',
          if (releaseAt != null) 'release_at': releaseAt.toIso8601String(),
        },
        options: _options,
      );
      return;
    }
    await UploadService(dio: _dio).uploadImage(
      endpoint: '${_baseUrl}artist/albums',
      image: artwork,
      field: 'artwork',
      onProgress: onProgress,
      fields: {
        'title': title,
        'release_type': type,
        'description': description ?? '',
        if (releaseAt != null) 'release_at': releaseAt.toIso8601String(),
      },
    );
  }

  Future<List<MusicAlbum>> artistAlbums() async {
    final response = await _dio.get(
      '${_baseUrl}artist/albums',
      options: _options,
    );
    return albums(response.data['albums']);
  }

  Future<void> uploadTrack({
    required String title,
    required File audio,
    File? artwork,
    String? genre,
    int? albumId,
    String? lyrics,
    DateTime? releaseAt,
    bool explicit = false,
    bool isPremium = false,
    double unlockPrice = 0,
    ProgressCallback? onProgress,
  }) async {
    await UploadService(dio: _dio).uploadMusic(
      endpoint: '${_baseUrl}artist/tracks',
      audio: audio,
      artwork: artwork,
      onProgress: onProgress,
      fields: {
        'title': title,
        'genre': genre ?? '',
        'lyrics': lyrics ?? '',
        'is_explicit': explicit ? 1 : 0,
        'is_premium': isPremium ? 1 : 0,
        'unlock_price': isPremium ? unlockPrice : 0,
        'status': 'approved',
        'allow_social_use': 1,
        if (albumId != null) 'album_id': albumId,
        if (releaseAt != null) 'release_at': releaseAt.toIso8601String(),
      },
    );
  }

  static List<MusicTrack> tracks(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((e) => MusicTrack.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static List<MusicAlbum> albums(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((e) => MusicAlbum.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static List<MusicGenre> genres(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((e) => MusicGenre.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
