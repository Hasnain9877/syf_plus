import '/model/successmodel.dart';
import 'package:flutter/material.dart';
import '/webservice/apiservice.dart';

class PlayerProvider extends ChangeNotifier {
  SuccessModel addViewModel = SuccessModel();
  SuccessModel successModel = SuccessModel();

  bool loading = false;
  Set<String> viewedIds = {};
  Map<String, int> viewCountMap = {};

  String key(String type, String id) => "$type-$id";

  bool isAlreadyViewed(String type, String id) {
    return viewedIds.contains(key(type, id));
  }

  void markViewed(String type, String id, int totalView) {
    final k = key(type, id);

    viewedIds.add(k);
    viewCountMap[k] = totalView + 1;

    notifyListeners();
  }

  int getView(String type, String id, int apiCount) {
    final k = key(type, id);
    return viewCountMap[k] ?? apiCount;
  }

  // ── Player UI state ──────────────────────────────────────────────────────
  bool isInitialized = false;
  bool showPlayIcon = false;
  bool isMuted = false;
  bool isVisible = false;

  /// Update one or more UI fields and rebuild listeners.
  void updateState({
    bool? initialized,
    bool? playIcon,
    bool? muted,
    bool? visible,
  }) {
    if (initialized != null) isInitialized = initialized;
    if (playIcon != null) showPlayIcon = playIcon;
    if (muted != null) isMuted = muted;
    if (visible != null) isVisible = visible;
    notifyListeners();
  }

  /// Reset player UI state WITHOUT notifying listeners.
  /// Call this during widget dispose to avoid "setState after dispose" errors.
  void silentReset() {
    isInitialized = false;
    showPlayIcon = false;
    isVisible = false;
  }

  // ── API calls ─────────────────────────────────────────────────────────────
  Future<void> addVideoView(dynamic contenttype, contentid, duration) async {
    addViewModel = await ApiService().addView(
      contenttype,
      contentid,
      duration: duration,
    );
  }

  Future<void> getVideoDuration(
    dynamic reelId,
    type,
    watchTime,
    totalDuration,
  ) async {
    successModel = await ApiService().videoDuration(
      reelId,
      type,
      watchTime,
      totalDuration,
    );
  }

  void clearProvider() {
    addViewModel = SuccessModel();
    loading = false;
    successModel = SuccessModel();
    silentReset();
  }
}
