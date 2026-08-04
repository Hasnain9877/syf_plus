import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../utils/constant.dart';
import '../../utils/sharedpre.dart';

class LiveBackendService {
  LiveBackendService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic> data = const {},
    bool signed = false,
    String? signatureSecret,
  }) async {
    final storedDeviceToken =
        (await SharedPre().read('devicetoken'))?.toString().trim() ?? '';
    final payload = <String, dynamic>{
      ...data,
      if (!data.containsKey('user_id') && Constant.userID != null)
        'user_id': Constant.userID,
      if (!data.containsKey('device_token') && storedDeviceToken.isNotEmpty)
        'device_token': storedDeviceToken,
    };

    final headers = <String, dynamic>{};
    if (signed && signatureSecret != null && signatureSecret.isNotEmpty) {
      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final nonce = '${DateTime.now().microsecondsSinceEpoch}-${Constant.userID ?? 0}';
      final canonicalBody = jsonEncode(payload);
      final canonical = '$timestamp.$nonce.$canonicalBody';
      final signature = Hmac(sha256, utf8.encode(signatureSecret))
          .convert(utf8.encode(canonical))
          .toString();
      headers.addAll({
        'X-Live-Timestamp': timestamp.toString(),
        'X-Live-Nonce': nonce,
        'X-Live-Signature': signature,
      });
    }

    final response = await _dio.post(
      endpoint,
      data: FormData.fromMap(payload),
      options: Options(headers: headers),
    );
    final value = response.data;
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return {'success': true, 'data': value};
  }

  // Phase 1-2: authoritative session lifecycle.
  Future<Map<String, dynamic>> activateLive(Map<String, dynamic> data) =>
      post('activate_live', data: data);
  Future<Map<String, dynamic>> failLiveStart(Map<String, dynamic> data) =>
      post('fail_live_start', data: data);
  Future<Map<String, dynamic>> updateConnection(Map<String, dynamic> data) =>
      post('update_live_connection', data: data);
  Future<Map<String, dynamic>> hostHeartbeat(Map<String, dynamic> data) =>
      post('live_heartbeat', data: data);
  Future<Map<String, dynamic>> sessionStatus(Map<String, dynamic> data) =>
      post('live_session_status', data: data);
  Future<Map<String, dynamic>> beginEndLive(Map<String, dynamic> data) =>
      post('begin_end_live', data: data);

  // Phase 3: viewers, interactions, moderation and guests.
  Future<Map<String, dynamic>> prepareViewerJoin(Map<String, dynamic> data) =>
      post('prepare_live_viewer_join', data: data);
  Future<Map<String, dynamic>> confirmViewerJoin(Map<String, dynamic> data) =>
      post('confirm_live_viewer_join', data: data);
  Future<Map<String, dynamic>> viewerHeartbeat(Map<String, dynamic> data) =>
      post('live_viewer_heartbeat', data: data);
  Future<Map<String, dynamic>> leaveViewer(Map<String, dynamic> data) =>
      post('leave_live_viewer', data: data);
  Future<Map<String, dynamic>> viewerStats(Map<String, dynamic> data) =>
      post('live_viewer_stats', data: data);
  Future<Map<String, dynamic>> postComment(Map<String, dynamic> data) =>
      post('post_live_comment', data: data);
  Future<Map<String, dynamic>> sendReaction(Map<String, dynamic> data) =>
      post('send_live_reaction', data: data);
  Future<Map<String, dynamic>> listInteractions(Map<String, dynamic> data) =>
      post('list_live_interactions', data: data);
  Future<Map<String, dynamic>> deleteComment(Map<String, dynamic> data) =>
      post('delete_live_comment', data: data);
  Future<Map<String, dynamic>> interactionStats(Map<String, dynamic> data) =>
      post('live_interaction_stats', data: data);
  Future<Map<String, dynamic>> moderateViewer(Map<String, dynamic> data) =>
      post('moderate_live_viewer', data: data);
  Future<Map<String, dynamic>> reportUser(Map<String, dynamic> data) =>
      post('report_live_user', data: data);
  Future<Map<String, dynamic>> participationStatus(Map<String, dynamic> data) =>
      post('live_participation_status', data: data);
  Future<Map<String, dynamic>> moderationActions(Map<String, dynamic> data) =>
      post('list_live_moderation_actions', data: data);
  Future<Map<String, dynamic>> requestGuestAccess(Map<String, dynamic> data) =>
      post('request_live_guest_access', data: data);
  Future<Map<String, dynamic>> respondGuestRequest(Map<String, dynamic> data) =>
      post('respond_live_guest_request', data: data);
  Future<Map<String, dynamic>> cancelOrLeaveGuest(Map<String, dynamic> data) =>
      post('cancel_or_leave_live_guest', data: data);
  Future<Map<String, dynamic>> guestRequests(Map<String, dynamic> data) =>
      post('list_live_guest_requests', data: data);
  Future<Map<String, dynamic>> guestStatus(Map<String, dynamic> data) =>
      post('live_guest_status', data: data);

  // Phase 4A: stream reliability.
  Future<Map<String, dynamic>> acquireLock(Map<String, dynamic> data) =>
      post('acquire_live_session_lock', data: data);
  Future<Map<String, dynamic>> reliabilityHeartbeat(Map<String, dynamic> data) =>
      post('live_host_reliability_heartbeat', data: data);
  Future<Map<String, dynamic>> recoverStream(Map<String, dynamic> data) =>
      post('recover_live_stream', data: data);
  Future<Map<String, dynamic>> syncState(Map<String, dynamic> data) =>
      post('live_stream_sync_state', data: data);
  Future<Map<String, dynamic>> reconcileStream(Map<String, dynamic> data) =>
      post('reconcile_live_stream', data: data);
  Future<Map<String, dynamic>> releaseLock(Map<String, dynamic> data) =>
      post('release_live_session_lock', data: data);

  // Phase 4B: recording and replay.
  Future<Map<String, dynamic>> startRecording(Map<String, dynamic> data) =>
      post('start_live_recording', data: data);
  Future<Map<String, dynamic>> pauseRecording(Map<String, dynamic> data) =>
      post('pause_live_recording', data: data);
  Future<Map<String, dynamic>> resumeRecording(Map<String, dynamic> data) =>
      post('resume_live_recording', data: data);
  Future<Map<String, dynamic>> stopRecording(Map<String, dynamic> data) =>
      post('stop_live_recording', data: data);
  Future<Map<String, dynamic>> recordingStatus(Map<String, dynamic> data) =>
      post('live_recording_status', data: data);
  Future<Map<String, dynamic>> updateReplayVisibility(Map<String, dynamic> data) =>
      post('update_live_replay_visibility', data: data);
  Future<Map<String, dynamic>> replay(Map<String, dynamic> data) =>
      post('get_live_replay', data: data);
  Future<Map<String, dynamic>> trackReplayView(Map<String, dynamic> data) =>
      post('track_live_replay_view', data: data);
  Future<Map<String, dynamic>> replayAnalytics(Map<String, dynamic> data) =>
      post('live_replay_analytics', data: data);
  Future<Map<String, dynamic>> recordings(Map<String, dynamic> data) =>
      post('list_live_recordings', data: data);

  // Phase 4C: analytics and monetization.
  Future<Map<String, dynamic>> trackAnalytics(Map<String, dynamic> data) =>
      post('track_live_analytics_event', data: data);
  Future<Map<String, dynamic>> sessionAnalytics(Map<String, dynamic> data) =>
      post('live_session_analytics', data: data);
  Future<Map<String, dynamic>> creatorDashboard(Map<String, dynamic> data) =>
      post('live_creator_dashboard', data: data);
  Future<Map<String, dynamic>> earningHistory(Map<String, dynamic> data) =>
      post('live_earning_history', data: data);

  // Phase 4D: notification inbox and preferences.
  Future<Map<String, dynamic>> notificationInbox(Map<String, dynamic> data) =>
      post('live_notification_inbox', data: data);
  Future<Map<String, dynamic>> markNotificationRead(Map<String, dynamic> data) =>
      post('mark_live_notification_read', data: data);
  Future<Map<String, dynamic>> markAllNotificationsRead(Map<String, dynamic> data) =>
      post('mark_all_live_notifications_read', data: data);
  Future<Map<String, dynamic>> notificationPreferences(Map<String, dynamic> data) =>
      post('get_live_notification_preferences', data: data);
  Future<Map<String, dynamic>> updateNotificationPreferences(Map<String, dynamic> data) =>
      post('update_live_notification_preferences', data: data);
  Future<Map<String, dynamic>> deleteNotification(Map<String, dynamic> data) =>
      post('delete_live_notification', data: data);

  // Phase 4E: public production health.
  Future<Map<String, dynamic>> productionHealth() =>
      post('live_production_health');
}
