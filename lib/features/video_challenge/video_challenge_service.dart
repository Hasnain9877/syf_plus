import 'package:dio/dio.dart';
import 'package:syfplus/core/network/api_client.dart';
import 'package:syfplus/utils/constant.dart';
import 'package:syfplus/utils/sharedpre.dart';

class VideoChallengeService {
  VideoChallengeService({Dio? client}) : _dio = client ?? ApiClient.instance.dio;

  final Dio _dio;

  String get _base => '${Constant.baseurl}video-challenges';

  Future<Options> _options() async {
    final token = (await SharedPre().read('devicetoken'))?.trim() ?? '';
    return Options(
      headers: <String, dynamic>{
        'Accept': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );
  }

  Future<Map<String, dynamic>> list({String search = ''}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _base,
      queryParameters: <String, dynamic>{
        if (search.trim().isNotEmpty) 'search': search.trim(),
      },
      options: await _options(),
    );
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> detail(
    int challengeId, {
    String search = '',
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '$_base/$challengeId',
      queryParameters: <String, dynamic>{
        if (search.trim().isNotEmpty) 'search': search.trim(),
      },
      options: await _options(),
    );
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> requirements(int nomineeId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '$_base/nominees/$nomineeId/requirements',
      options: await _options(),
    );
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> recordWatch({
    required int nomineeId,
    required int watchedSeconds,
    required int watchedPercent,
    required String sessionKey,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_base/nominees/$nomineeId/watch',
      data: <String, dynamic>{
        'watched_seconds': watchedSeconds,
        'watched_percent': watchedPercent,
        'session_key': sessionKey,
      },
      options: await _options(),
    );
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> follow(int userId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '${Constant.baseurl}add_remove_follow',
      data: FormData.fromMap(<String, dynamic>{
        'user_id': Constant.userID ?? '0',
        'to_user_id': userId,
      }),
      options: await _options(),
    );
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> vote(int nomineeId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_base/nominees/$nomineeId/vote',
      options: await _options(),
    );
    return _asMap(response.data);
  }

  Future<void> trackShare(int nomineeId, String channel) async {
    await _dio.post<Map<String, dynamic>>(
      '$_base/nominees/$nomineeId/share',
      data: <String, dynamic>{'channel': channel},
      options: await _options(),
    );
  }

  Future<Map<String, dynamic>> leaderboard(int challengeId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '$_base/$challengeId/leaderboard',
      options: await _options(),
    );
    return _asMap(response.data);
  }


  Future<Map<String, dynamic>> applicationStatus(int challengeId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '$_base/$challengeId/application',
      options: await _options(),
    );
    return _asMap(response.data);
  }

  Future<List<Map<String, dynamic>>> applicationVideos(int challengeId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '$_base/$challengeId/application-videos',
      options: await _options(),
    );
    final body = _asMap(response.data);
    final rows = body['data'];
    return (rows is List ? rows : const <dynamic>[])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .where(_isAvailableReel)
        .toList();
  }

  /// Only reels/shorts that still exist and are available may be used for a
  /// video-challenge application. Normal feed posts and long-form videos are
  /// deliberately excluded.
  static bool _isAvailableReel(Map<String, dynamic> video) {
    dynamic firstValue(List<String> keys) {
      for (final key in keys) {
        if (video.containsKey(key) && video[key] != null) return video[key];
      }
      return null;
    }

    bool truthy(dynamic value) =>
        value == true || value == 1 || value?.toString().toLowerCase() == 'true' || value?.toString() == '1';
    bool falsy(dynamic value) =>
        value == false || value == 0 || value?.toString().toLowerCase() == 'false' || value?.toString() == '0';

    final rawType = firstValue(<String>[
      'content_type', 'feed_type', 'post_type', 'media_type', 'type',
    ]);
    final type = rawType?.toString().trim().toLowerCase() ?? '';
    final reelFlag = firstValue(<String>['is_reel', 'reel_id']);
    final isReel = truthy(reelFlag) ||
        (int.tryParse(reelFlag?.toString() ?? '') ?? 0) > 0 ||
        rawType == 1 ||
        type == '1' ||
        type == 'reel' ||
        type == 'reels' ||
        type == 'short' ||
        type == 'shorts';
    if (!isReel) return false;

    if (truthy(firstValue(<String>['is_deleted', 'deleted', 'trashed']))) {
      return false;
    }
    final available = firstValue(<String>['is_available', 'available', 'is_active', 'active']);
    if (available != null && falsy(available)) return false;

    final status = firstValue(<String>['status', 'video_status', 'post_status'])
            ?.toString()
            .trim()
            .toLowerCase() ??
        '';
    if (<String>{'deleted', 'removed', 'unavailable', 'inactive', 'blocked', 'rejected'}.contains(status)) {
      return false;
    }

    final id = int.tryParse('${video['id'] ?? video['feed_id'] ?? ''}') ?? 0;
    return id > 0;
  }

  Future<Map<String, dynamic>> applyAsNominee({
    required int challengeId,
    required int feedId,
    required String introduction,
    String message = '',
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_base/$challengeId/application',
      data: <String, dynamic>{
        'feed_id': feedId,
        'introduction': introduction,
        'application_message': message,
        'accepted_rules': 1,
        'owns_video': 1,
      },
      options: await _options(),
    );
    return _asMap(response.data);
  }

  static String errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      if (error.message != null && error.message!.trim().isNotEmpty) {
        return error.message!;
      }
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return <String, dynamic>{};
  }
}
