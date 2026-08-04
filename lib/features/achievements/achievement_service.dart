import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import 'achievement_model.dart';
class AchievementService {
 AchievementService({Dio? dio}):_dio=dio??ApiClient.instance.dio; final Dio _dio;
 Future<List<Achievement>> load(String userId) async {
  final r=await _dio.post('creator-achievements',data:FormData.fromMap({'user_id':userId}));
  final raw=r.data is Map?r.data['result']:null;if(raw is! List)return const [];
  return raw.whereType<Map>().map((e)=>Achievement.fromJson(Map<String,dynamic>.from(e))).toList();
 }
 Future<void> markSeen(String userId,int id)=>_dio.post('creator-achievements/seen',data:FormData.fromMap({'user_id':userId,'achievement_id':id}));
}
