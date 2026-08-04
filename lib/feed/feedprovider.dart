import 'dart:async';
import '/model/shortmodel.dart' as short;
import '/model/storymodel.dart' as story;
import '/model/userlistmodel.dart' as user;
import 'package:flutter/material.dart';
import '/model/feedmodel.dart' as feedpost;
import '/model/successmodel.dart';
import '/webservice/apiservice.dart';
import '../services/offline_content_cache.dart';

class FeedProvider extends ChangeNotifier {
  /* Get All Feed  */
  feedpost.FeedModel postModel = feedpost.FeedModel();

  int? totalRows, totalPage, currentPage;
  bool? isMorePage;
  List<feedpost.Result>? feedPostList = [];
  bool loading = false, loadMore = false;

  /* Story Model */
  story.StoryModel storyModel = story.StoryModel();
  int? totalStoryRows, totalStoryPage, currentStoryPage;
  bool? isStoryMorePage;
  List<story.Result>? storyList = [];
  bool loadingStory = false, loadMoreStory = false;

  /* Firebase share content data */
  /* 1-Reels, 2-Story, 3-Feed, 4-Ads */

  int? pageIndex = 0;
  void setChanges(int index) {
    pageIndex = index;

    notifyListeners();
  }

  /* User List */

  user.UserListModel userListModel = user.UserListModel();
  List<user.Result>? suggestionUserList = [];
  bool loadingSuggestion = false, loadMoreSuggestion = false;
  int? totalSuggestionyRows, totalSuggestionPage, currentSuggestionPage;
  bool? isSuggestionMorePage;

  Future<void> getSuggestion(dynamic pageNo, {removeUserId}) async {
    loadingSuggestion =
        (pageNo.toString() == '1' && suggestionUserList!.isNotEmpty)
        ? false
        : true;

    userListModel = await ApiService().suggestionUserList(pageNo, removeUserId);
    if (userListModel.status == 200) {
      setSuggestionPaginationData(
        userListModel.totalRows,
        userListModel.totalPage,
        userListModel.currentPage,
        userListModel.morePage,
      );
      if ((userListModel.result?.length ?? 0) > 0) {
        for (var item in userListModel.result ?? []) {
          suggestionUserList?.add(item);
        }

        // remove duplicates
        final map = {for (var e in suggestionUserList!) e.id: e};
        suggestionUserList = map.values.toList();

        setSuggestioLoadMore(false);
      }
    }
    loadingSuggestion = false;
    notifyListeners();
  }

  /* Remove User */

  Future<void> getRemoveUser(dynamic pageNo, position, {removeUserId}) async {
    suggestionUserList?.removeAt(position);
    notifyListeners();
    userListModel = await ApiService().suggestionUserList(removeUserId, pageNo);
  }

  void setSuggestionPaginationData(
    int? totalSuggestionyRows,
    totalSuggestionPage,
    currentSuggestionPage,
    bool? isSuggestionMorePage,
  ) {
    this.currentSuggestionPage = currentSuggestionPage;
    this.totalSuggestionyRows = totalSuggestionyRows;
    this.totalSuggestionPage = totalSuggestionPage;
    this.isSuggestionMorePage = isSuggestionMorePage;
    notifyListeners();
  }

  void setSuggestioLoadMore(bool loadMoreSuggestion) {
    this.loadMoreSuggestion = loadMoreSuggestion;
    notifyListeners();
  }

  /* ========================= END ================== */
  /* Delete Post Comment */
  SuccessModel successModel = SuccessModel();

  /* PageView Arrow */
  int? cBannerIndex = 0;

  void setCurrentBanner(dynamic position) {
    cBannerIndex = position;
    notifyListeners();
  }

  bool profileloading = false;

  Future<void> getStory(dynamic pageNo) async {
    loadingStory = (pageNo.toString() == '1' && storyList!.isNotEmpty)
        ? false
        : true;

    storyModel = await ApiService().storyResponse(pageNo);
    if (storyModel.status == 200) {
      setStoryPaginationData(
        storyModel.totalRows,
        storyModel.totalPage,
        storyModel.currentPage,
        storyModel.morePage,
      );

      if (storyModel.result != null && (storyModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (storyModel.result?.length ?? 0); i++) {
          storyList?.add(storyModel.result?[i] ?? story.Result());
        }
        final Map<int, story.Result> postMap = {};
        storyList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        storyList = postMap.values.toList();
        setStoryLoadMore(false);
      }
    }
    loadingStory = false;
    notifyListeners();
  }

  Future<story.Result?> fetchSingleStory(String storyId) async {
    loadingStory = true;
    notifyListeners();
    try {
      final model = await ApiService().getSingleStory(storyId);
      if (model.status == 200 &&
          model.result != null &&
          model.result!.isNotEmpty) {
        final userData = model.result!.first;
        if (userData.story != null && userData.story!.isNotEmpty) {
          return userData;
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching single story: $e');
      return null;
    } finally {
      loadingStory = false;
      notifyListeners();
    }
  }

  void setStoryPaginationData(
    int? totalStoryRows,
    totalStoryPage,
    currentStoryPage,
    bool? isStoryMorePage,
  ) {
    this.currentStoryPage = currentStoryPage;
    this.totalStoryRows = totalStoryRows;
    this.totalStoryPage = totalStoryPage;
    isStoryMorePage = isStoryMorePage;
    notifyListeners();
  }

  void setStoryLoadMore(bool loadMore) {
    loadMoreStory = loadMore;
    notifyListeners();
  }

  /* Suggestion followers  */
  Future<void> getSuggestionFollowUnFollow(dynamic position, toUserId) async {
    successModel = await ApiService().followUnfollow(toUserId);
    suggestionUserList?.removeAt(position);
    notifyListeners();
  }

  /* END */
  /* ================================= Get All Feeds Start ================================== */

  Future<void> getAllFeed(dynamic pageNo) async {
    final firstPage = pageNo.toString() == '1';

    if (firstPage && (feedPostList?.isEmpty ?? true)) {
      final cached = await OfflineContentCache.loadFeed();
      if (cached != null && (cached.result?.isNotEmpty ?? false)) {
        _applyFeedModel(cached, replace: true);
        notifyListeners();
      }
    }

    loading = firstPage && (feedPostList?.isNotEmpty ?? false) ? false : true;
    notifyListeners();

    try {
      final response = await ApiService().getFeedPost(pageNo);
      postModel = response;
      if (response.status == 200) {
        _applyFeedModel(response, replace: firstPage);
        if (firstPage) await OfflineContentCache.saveFeed(response);
        setLoadMore(false);
      }
    } catch (_) {
      // Retain cached/current feed instead of replacing it with an error screen.
      setLoadMore(false);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _applyFeedModel(feedpost.FeedModel model, {required bool replace}) {
    setPaginationData(
      model.totalRows,
      model.totalPage,
      model.currentPage,
      model.morePage,
    );
    final incoming = model.result ?? const <feedpost.Result>[];
    if (incoming.isEmpty) return;

    if (replace) feedPostList = [];
    feedPostList ??= [];
    feedPostList!.addAll(incoming);
    final deduplicated = <int, feedpost.Result>{};
    for (final item in feedPostList!) {
      deduplicated[item.id ?? item.hashCode] = item;
    }
    feedPostList = deduplicated.values.toList();
  }

  void setPaginationData(
    int? totalRows,
    int? totalPage,
    int? currentPage,
    bool? morePage,
  ) {
    this.currentPage = currentPage;
    this.totalRows = totalRows;
    this.totalPage = totalPage;
    isMorePage = morePage;
    notifyListeners();
  }

  void setLoadMore(bool loadMore) {
    this.loadMore = loadMore;
    notifyListeners();
  }

  /* Suggestion reel show */
  bool loadingSuggestionReel = false;
  bool loadMoreSuggestionReel = false;
  short.ShortModel shortModel = short.ShortModel();
  List<short.Result>? shortVideoList = [];
  int? totalSuggestionReelRows,
      totalSuggestionReelPage,
      currentSuggestionReelPage;
  bool? moreSuggestionReelPage;

  Future<void> getShortList(int pageNo) async {
    loadingSuggestionReel =
        (pageNo.toString() == '1' && shortVideoList!.isNotEmpty) ? false : true;

    shortModel = await ApiService().shrotslist("2", pageNo);
    if (shortModel.status == 200) {
      setSuggestionReelPaginationData(
        shortModel.totalRows,
        shortModel.totalPage,
        shortModel.currentPage,
        shortModel.morePage,
      );
      if ((shortModel.result?.length ?? 0) > 0) {
        for (var item in shortModel.result ?? []) {
          shortVideoList?.add(item);
        }

        final map = {for (var e in shortVideoList!) e.id: e};
        shortVideoList = map.values.toList();

        setSuggestionReelLoadMore(false);
      }
    }
    loadingSuggestionReel = false;
    notifyListeners();
  }

  void setSuggestionReelPaginationData(
    int? totalSuggestionReelRows,
    int? totalSuggestionReelPage,
    int? currentSuggestionReelPage,
    bool? moreSuggestionReelPage,
  ) {
    this.currentSuggestionReelPage = currentSuggestionReelPage;
    this.totalSuggestionReelRows = totalSuggestionReelRows;
    this.totalSuggestionReelPage = totalSuggestionReelPage;
    this.moreSuggestionReelPage = moreSuggestionReelPage;
    notifyListeners();
  }

  void setSuggestionReelLoadMore(bool loadMoreSuggestionReel) {
    this.loadMoreSuggestionReel = loadMoreSuggestionReel;
    notifyListeners();
  }

  /* New Tab */
  int? tabValueIndex = 0;
  String? tabValueName = "discover";

  void setTabValue(int index, String name) {
    tabValueIndex = index;
    tabValueName = name;
    notifyListeners();
  }

  void clearProvider() {
    /* Get All Feed  */
    postModel = feedpost.FeedModel();
    pageIndex = 0;
    totalRows;
    totalPage;
    currentPage;
    isMorePage = false;
    feedPostList = [];
    feedPostList?.clear();
    loading = false;
    loadMore = false;
    storyModel = story.StoryModel();
    storyList = [];
    storyList?.clear();
    loadingStory = false;
    loadMoreStory = false;
    totalStoryRows;
    totalStoryPage;
    currentStoryPage;
    isStoryMorePage = false;
    /* Add Remove Subscriber */

    profileloading = false;

    /* Delete Post Comment */
    successModel = SuccessModel();

    tabValueIndex = 0;
    tabValueName = "discover";
    /* User Data */
    userListModel = user.UserListModel();
    suggestionUserList = [];
    suggestionUserList?.clear();
    loadingSuggestion = false;
    loadMoreSuggestion = false;
    totalSuggestionyRows;
    totalSuggestionPage;
    currentSuggestionPage;
    isSuggestionMorePage = false;

    /* Suggestion */
    loadingSuggestionReel = false;
    loadMoreSuggestionReel = false;
    shortModel = short.ShortModel();
    shortVideoList = [];
    shortVideoList?.clear();
    totalSuggestionReelRows;
    totalSuggestionReelPage;
    currentSuggestionReelPage;
    moreSuggestionReelPage;
  }
}
