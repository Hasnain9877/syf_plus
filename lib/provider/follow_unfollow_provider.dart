import '../webservice/apiservice.dart';
import '/model/successmodel.dart';
import 'package:flutter/material.dart';

class FollowUnfollowProvider extends ChangeNotifier {
  SuccessModel successModel = SuccessModel();

  Map<String, bool> _followState = {};
  Map<String, int> _followersCount = {};

  /// STEP 1️⃣ Initialize from API (ONLY ONCE per channel)
  void setInitialData({
    required String channelId,
    required bool isFollow,
    required int followers,
    bool isChannel = false,
  }) {
    _followState.putIfAbsent(channelId, () => isFollow);

    /// 🔥 overwrite followers ONLY for channel details page
    if (isChannel) {
      _followersCount[channelId] = followers;
    } else {
      _followersCount.putIfAbsent(channelId, () => followers);
    }
    notifyListeners();
  }

  /// STEP 2️⃣ Read follow state
  bool isFollowing(String channelId) {
    return _followState[channelId] ?? false;
  }

  /// STEP 3️⃣ Read followers count
  int followers(String channelId) {
    return _followersCount[channelId] ?? 0;
  }

  /// STEP 4️⃣ Toggle follow / unfollow
  Future<void> followUnfollow(
    String channelId,
    dynamic item, {
    bool isChannel = false,
  }) async {
    final wasFollowing = _followState[channelId] ?? false;
    final oldFollowers = _followersCount[channelId] ?? 0;

    /// Follow state always updates
    _followState[channelId] = !wasFollowing;
    item.isFollow = _followState[channelId]! ? 1 : 0;

    /// Followers only on details page
    if (isChannel) {
      _followersCount[channelId] = oldFollowers + (wasFollowing ? -1 : 1);
      item.followers = _followersCount[channelId];
    }

    notifyListeners();

    successModel = await ApiService().followUnfollow(channelId);

    if (successModel.status != 200) {
      _followState[channelId] = wasFollowing;
      item.isFollow = wasFollowing ? 1 : 0;

      if (isChannel) {
        _followersCount[channelId] = oldFollowers;
        item.followers = oldFollowers;
      }

      notifyListeners();
    }
  }

  void clearProvider() {
    _followState = {};
    _followersCount = {};
    successModel = SuccessModel();
  }
}
