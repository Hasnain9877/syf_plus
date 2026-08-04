import 'dart:convert';

import '/model/successmodel.dart';
import '/utils/utils.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class UploadFeedProvider extends ChangeNotifier {
  int isComment = 1;
  int isLike = 1;

  /* Post Content Upload Api */
  // // bool loading = false;
  // PostContentUploadModel postContentUploadModel = PostContentUploadModel();
  // bool loading = false;

  /* Upload Post Api */
  SuccessModel successModel = SuccessModel();
  bool uploadLoading = false;
  bool isSubscription = false;

  List<Map<String, dynamic>> collaborators = [];
  String? selectedMusicId;
  String? selectedMusicTitle;
  int selectedMusicStartMs = 0;
  int selectedMusicEndMs = 0;

  void setMusic(String? id, String? title, {int startMs = 0, int endMs = 0}) {
    selectedMusicId = id;
    selectedMusicTitle = title;
    selectedMusicStartMs = startMs;
    selectedMusicEndMs = endMs;
    notifyListeners();
  }

  void addCollaborator(Map<String, dynamic> user) {
    if (collaborators.length >= 10) {
      // max 10
      return;
    }
    if (!collaborators.any((c) => c['id'] == user['id'])) {
      collaborators.add(user);
      notifyListeners();
    }
  }

  void removeCollaborator(int userId) {
    collaborators.removeWhere((c) => c['id'] == userId);
    notifyListeners();
  }

  void clearCollaborators() {
    collaborators.clear();
    notifyListeners();
  }

  String get collaboratorsJson {
    return jsonEncode(collaborators.map((c) => c['id']).toList());
  }

  void toggleSubscription(bool value) {
    isSubscription = value;
    notifyListeners();
  }

  void setLike(int value) {
    isLike = value;
    notifyListeners();
  }

  void setComment(int value) {
    isComment = value;
    notifyListeners();
  }

  void setSubscription(bool value) {
    isSubscription = value;
    notifyListeners();
  }

  Future<void> updatePost(
    String feedId,
    String description,
    int isLike,
    int isComment,
    String postContent,
    String address,
    String area,
    String city,
    String state,
    String country,
    String pincode,
    String latitude,
    String longitude,
    String isSubscription,
    String collaboratorsJson,
  ) async {
    setFeedUploadLoading(true);
    successModel = await ApiService().updateFeed(
      feedId,
      description,
      isLike,
      isComment,
      postContent,
      address,
      area,
      city,
      state,
      country,
      pincode,
      latitude,
      longitude,
      isSubscription,
      collaboratorsJson,
      selectedMusicId,
      selectedMusicStartMs,
      selectedMusicEndMs,
    );
    setFeedUploadLoading(false);
    notifyListeners();
  }

  Future<void> uploadPost(
    dynamic description,
    isLike,
    isComment,
    postContent,
    address,
    area,
    city,
    state,
    country,
    pincode,
    latitude,
    longitude,
    isSubscription,
    String collaboratorsJson,
  ) async {
    setFeedUploadLoading(true);
    successModel = await ApiService().uploadFeedResponse(
      description,
      isLike,
      isComment,
      postContent,
      address,
      area,
      city,
      state,
      country,
      pincode,
      latitude,
      longitude,
      isSubscription,
      collaboratorsJson,
      selectedMusicId,
      selectedMusicStartMs,
      selectedMusicEndMs,
    );
    setFeedUploadLoading(false);
    notifyListeners();
  }

  void setFeedUploadLoading(dynamic isSending) {
    uploadLoading = isSending;
    notifyListeners();
  }

  /* Set Comment ON / OFF */
  void toggleComment() {
    isComment = isComment == 0 ? 1 : 0; // Toggle between 1 and 0
    printLog(isComment.toString());
    notifyListeners();
  }

  /* Set Like ON / OFF */
  void toggleLike() {
    isLike = isLike == 0 ? 1 : 0; // Toggle between 1 and 0
    notifyListeners();
  }

  void clearProvider() {
    isComment = 1;
    isLike = 1;
    successModel = SuccessModel();
    uploadLoading = false;
    isSubscription = false;
    selectedMusicId = null;
    selectedMusicTitle = null;
    selectedMusicStartMs = 0;
    selectedMusicEndMs = 0;
    collaborators.clear();
  }
}
