import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

import '../../../utils/constant.dart';
import '../domain/artist_status.dart';

class ArtistStatusRepository {
  ArtistStatusRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<ArtistStatus> fetchForUser(String userId) async {
    final response = await _dio.post(
      '${Constant.baseurl}music/artist/status',
      data: FormData.fromMap({'user_id': userId}),
    );

    final raw = response.data is Map ? response.data['data'] : null;
    final data = raw is Map
        ? Map<String, dynamic>.from(raw)
        : <String, dynamic>{};

    return ArtistStatus.fromMap(data);
  }
}
