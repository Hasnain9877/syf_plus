import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../utils/constant.dart';
import '../utils/sharedpre.dart';

class LiveEngagementService {
  final Dio _dio = ApiClient.instance.dio;
  Future<FormData> _data(Map<String,dynamic> values) async { values['user_id'] ??= Constant.userID; values['device_token'] = (await SharedPre().read('devicetoken'))?.toString() ?? ''; return FormData.fromMap(values); }
  Future<dynamic> _post(String endpoint, Map<String,dynamic> values) async => (await _dio.post('${Constant.baseurl}$endpoint',data:await _data(values))).data;
  Future<List<dynamic>> giftRankings(String sessionId) async {final r=await _post('get_live_gift_rankings',{'live_session_id':sessionId});return (r['result'] as List?)??[];}
  Future<List<dynamic>> moderators(String sessionId) async {final r=await _post('get_live_moderators',{'live_session_id':sessionId});return (r['result'] as List?)??[];}
  Future<Map<String,dynamic>?> pinnedComment(String sessionId) async {final r=await _post('get_pinned_live_comment',{'live_session_id':sessionId});return r['result'] is Map?Map<String,dynamic>.from(r['result']):null;}
  Future<void> assignModerator({required String sessionId,required String hostId,required String moderatorId})=>_post('assign_live_moderator',{'live_session_id':sessionId,'host_user_id':hostId,'moderator_user_id':moderatorId});
  Future<void> removeModerator({required String sessionId,required String hostId,required String moderatorId})=>_post('remove_live_moderator',{'live_session_id':sessionId,'host_user_id':hostId,'moderator_user_id':moderatorId});
  Future<void> pinComment({required String sessionId,required String hostId,required String commentText,String? commentId,String? commentUserId})=>_post('pin_live_comment',{'live_session_id':sessionId,'host_user_id':hostId,'comment_id':commentId,'comment_user_id':commentUserId,'comment_text':commentText});
  Future<void> unpinComment({required String sessionId,required String hostId})=>_post('unpin_live_comment',{'live_session_id':sessionId,'host_user_id':hostId});
  Future<void> recordGift({required String sessionId,required String hostId,required String senderId,required int coins,int? giftId,String? giftName})=>_post('record_live_gift',{'live_session_id':sessionId,'host_user_id':hostId,'sender_user_id':senderId,'coins':coins,'gift_id':giftId,'gift_name':giftName});
}
