import 'package:flutter/material.dart';
import '../feed/feed_details.dart';
import '../livestream/multiuserlive.dart';
import '../main.dart';
import '../pages/bottombarpages/profile.dart';
import '../pages/short_pages.dart';
import '../utils/utils.dart';

class NotificationRouter {
  static Future<void> open(Map<String, dynamic>? raw) async {
    if (raw == null || raw.isEmpty) return;
    final data = raw.map((k, v) => MapEntry(k.toString(), v));
    final type = (data['type'] ?? data['notification_type'] ?? '').toString().toLowerCase();
    final contentType = (data['content_type'] ?? data['video_type'] ?? data['item_type'] ?? '').toString().toLowerCase();
    final contentId = (data['content_id'] ?? data['type_id'] ?? data['post_id'] ?? data['reel_id'] ?? '').toString();
    final fromUserId = (data['from_user_id'] ?? data['user_id'] ?? data['profile_user_id'] ?? '').toString();
    final commentId = (data['comment_id'] ?? '').toString();

    if (data['room_id'] != null || type.contains('live')) {
      final roomId = (data['room_id'] ?? contentId).toString();
      if (roomId.isEmpty) return;
      await navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => MultiUserLive(
        isFake: (data['is_live_streaming_fake'] ?? '0').toString(),
        userImage: (data['user_image'] ?? '').toString(),
        isHost: data['is_host'] == true || data['is_host'].toString() == 'true',
        roomID: roomId,
        userID: fromUserId,
        userName: (data['full_name'] ?? data['user_name'] ?? '').toString(),
      )));
      return;
    }
    if (type.contains('follow') || contentType == 'profile') {
      await openProfile(fromUserId);
      return;
    }
    if (contentId.isEmpty) return;
    if (contentType.contains('reel') || type.contains('reel')) {
      await navigatorKey.currentState?.push(Utils.pageRoute(ShortPages(initialIndex: 0, reelId: contentId, shortType: 'notification'), 150));
      return;
    }
    await navigatorKey.currentState?.push(
      Utils.pageRoute(
        FeedDetails(
          feedId: contentId,
          initialCommentId: commentId.isEmpty ? null : commentId,
        ),
        150,
      ),
    );
  }

  static Future<void> openProfile(String? userId) async {
    final id = userId?.trim() ?? '';
    if (id.isEmpty) return;
    await navigatorKey.currentState?.push(Utils.pageRoute(Profile(toUserId: id, isAd: 0), 150));
  }
}
