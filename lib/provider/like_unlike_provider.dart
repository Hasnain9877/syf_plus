import 'package:flutter/material.dart';
import '../webservice/apiservice.dart';
import '/model/successmodel.dart';

class LikeUnlikeProvider extends ChangeNotifier {
  SuccessModel successModel = SuccessModel();

  Map<String, bool> likeMap = {};
  Map<String, int> likeCountMap = {};

  String likeKey({required String type, required String contentId}) {
    return "$type-$contentId";
  }

  void setInitialLikeData({
    required String type,
    required String contentId,
    required bool isLiked,
    required int totalLike,
  }) {
    final key = likeKey(type: type, contentId: contentId);

    likeMap[key] = isLiked;
    likeCountMap[key] = totalLike;

    notifyListeners();
  }

  Future<void> addLike({
    required String type,
    required String contentId,
    required String apiType,
  }) async {
    final key = likeKey(type: type, contentId: contentId);

    final previousLiked = likeMap[key] ?? false;
    final previousCount = likeCountMap[key] ?? 0;

    /// Optimistic update
    if (previousLiked) {
      likeMap[key] = false;
      likeCountMap[key] = previousCount > 0 ? previousCount - 1 : 0;
    } else {
      likeMap[key] = true;
      likeCountMap[key] = previousCount + 1;
    }

    notifyListeners();

    try {
      if (apiType == "short_api") {
        await ApiService().addRemoveLikeDislike(type, contentId);
      } else {
        await ApiService().feedLikeUnlike(contentId, type);
      }
    } catch (e) {
      /// Rollback if API fails
      likeMap[key] = previousLiked;
      likeCountMap[key] = previousCount;
      notifyListeners();
    }
  }

  void clearProvider() {
    likeMap = {};
    likeCountMap = {};
    successModel = SuccessModel();
  }
}
