import 'package:flutter/material.dart';

import '../model/user_gift_model.dart' as fetchgift;
import '/model/feedmodel.dart' as feed;
import '/model/shortmodel.dart' as short;
import '/model/successmodel.dart';
import '/model/user_highlight_content_model.dart';
import '/model/useradsmodel.dart' as ads;
import '/model/userlistmodel.dart';
import '/utils/constant.dart';
import '/utils/utils.dart';
import '/model/profilemodel.dart';
import '/webservice/apiservice.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileModel profileModel = ProfileModel();
  SuccessModel successModel = SuccessModel();
  ads.UserAdsModel userAdsModel = ads.UserAdsModel();
  UserHighlightContentModel userHighlightContentModel =
      UserHighlightContentModel();
  fetchgift.UserGiftModel fetchGiftModel = fetchgift.UserGiftModel();

  bool loading = false, profileloading = false, highlightLoading = false;
  bool loadMore = false;
  bool loadingUpdate = false;
  bool deletecontentLoading = false;
  int? deleteItemIndex;
  int position = 0;

  int? totalRows, totalPage, currentPage;
  bool? isMorePage;
  bool tabClick = false;

  int? pageIndex = 0;
  void setChanges(int index) {
    pageIndex = index;

    notifyListeners();
  }

  /* Subscription tab content type: "reel" | "feed" */
  String subscriptionTabType = "reel";
  void setSubscriptionTabType(String type) {
    subscriptionTabType = type;
    notifyListeners();
  }

  Future<ProfileModel?> getProfileById(String userId) async {
    try {
      ProfileModel profile = await ApiService().profile(userId);
      return profile;
    } catch (e) {
      return null;
    }
  }

  Future<void> getprofile(BuildContext context, toUserId) async {
    profileloading = true;
    profileModel = await ApiService().profile(toUserId);

    if (profileModel.status == 200 && (profileModel.result?.length ?? 0) > 0) {
      if (context.mounted) {
        if (toUserId == Constant.userID) {
          final pro = profileModel.result?[0];
          Utils.saveUserCreds(
            type: pro?.type.toString(),
            firebaseId: pro?.firebaseId.toString(),
            userID: pro?.id.toString(),
            channelName: pro?.userName.toString(),
            fullName: pro?.fullName.toString(),
            email: pro?.email.toString(),
            mobileNumber: pro?.mobileNumber.toString(),
            countrycode: pro?.countryCode.toString(),
            countryname: pro?.countryName.toString(),
            image: pro?.image.toString(),
            deviceType: pro?.deviceType.toString(),
            deviceToken: pro?.deviceToken.toString(),
            userIsBuy: pro?.isBuy.toString(),
            walletBalance: pro?.walletBalance.toString(),
            walletEarning: pro?.walletEarning.toString(),
            isBlock: pro?.isBlock.toString(),
            isPrivate: pro?.isPrivate.toString(),
            isLive: pro?.isLive.toString(),
            isVerified: pro?.isVerified.toString(),
            isEligible: pro?.isEligible.toString(),
            isSubscribed: pro?.isSubscribed.toString(),
            isSubscription: pro?.isSubscription.toString(),
            userFollowers: pro?.followers.toString(),
          );
        }
      }
    }
    profileloading = false;
    notifyListeners();
  }

  Future<void> getAddUnBlockUser(dynamic blockUserId) async {
    notifyListeners();
    successModel = await ApiService().addBlockuserResponse(blockUserId);
  }

  /* Bookmark api */

  /* Delete Feed api */
  Future<void> getDeleteFeed(dynamic index, feedId) async {
    deleteItemIndex = index;
    setDeleteF(true);
    successModel = await ApiService().userFeedDeletResponse(feedId);
    setDeleteF(false);
    feedList?.removeAt(index);
  }

  void setDeleteF(bool isDelete) {
    deletecontentLoading = isDelete;
    notifyListeners();
  }

  void providerNotified() {
    notifyListeners();
  }

  void changeTab(dynamic index) {
    position = index;
    notifyListeners();
  }

  /* User List */

  UserListModel userListModel = UserListModel();

  bool loadingSuggestion = false;

  Future<void> getSuggestion(dynamic pageNo, {removeUserId}) async {
    loadingSuggestion = true;
    userListModel = await ApiService().suggestionUserList(pageNo, removeUserId);

    loadingSuggestion = false;
    notifyListeners();
  } /* Remove User */

  Future<void> getSuggestionFollowUnFollow(dynamic position, toUserId) async {
    successModel = await ApiService().followUnfollow(toUserId);
    userListModel.result?.removeAt(position);
    notifyListeners();
  }

  Future<void> getRemoveUser(dynamic pageNo, position, {removeUserId}) async {
    userListModel.result?.removeAt(position);
    notifyListeners();
    userListModel = await ApiService().suggestionUserList(removeUserId, pageNo);
  }

  /* User Content Data started */

  /* Reel content api */

  short.ShortModel shortModel = short.ShortModel();
  List<short.Result>? shortList = [];

  Future<void> getReel(dynamic userId, pageNo) async {
    loading =
        (pageNo.toString() == "1" && shortList != null && shortList!.isNotEmpty)
        ? false
        : true;
    shortModel = await ApiService().userReelListResponse(userId, pageNo);

    if (shortModel.status == 200) {
      setPaginationData(
        shortModel.totalRows,
        shortModel.totalPage,
        shortModel.currentPage,
        shortModel.morePage,
      );
      if (shortModel.result != null && (shortModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (shortModel.result?.length ?? 0); i++) {
          shortList?.add(shortModel.result?[i] ?? short.Result());
        }
        final Map<int, short.Result> postMap = {};
        shortList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        shortList = postMap.values.toList();
        setLoadMore(false);
      }
    }
    loading = false;
    notifyListeners();
  }
  /* Load More ProgressBar */

  void setLoadMore(dynamic loadMore) {
    this.loadMore = loadMore;
    notifyListeners();
  }

  void setPaginationData(
    int? totalRows,
    int? totalPage,
    int? currentPage,
    bool? isMorePage,
  ) {
    this.currentPage = currentPage;
    this.totalRows = totalRows;
    this.totalPage = totalPage;
    this.isMorePage = isMorePage;
  }
  /* Feed content api */

  feed.FeedModel postModel = feed.FeedModel();
  List<feed.Result>? feedList = [];
  // Feed
  int? currentFeedPage;
  int? totalFeedPage, totalFeedRows;
  bool isFeedLoading = false;
  bool? isMoreFeed;
  bool feedLoadMore = false;

  Future<void> getFeed(dynamic userId, pageNo) async {
    isFeedLoading = true;
    postModel = await ApiService().userFeedResponse(userId, pageNo);

    if (postModel.status == 200) {
      setFeedPaginationData(
        postModel.totalRows,
        postModel.totalPage,
        postModel.currentPage,
        postModel.morePage,
      );
      if (postModel.result != null && (postModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (postModel.result?.length ?? 0); i++) {
          feedList?.add(postModel.result?[i] ?? feed.Result());
        }

        setFeedLoadMore(false);
      }
    }
    isFeedLoading = false;
    notifyListeners();
  }

  /* Subscription Reel content */
  Future<void> getSubscriptionReel(dynamic subUserId, dynamic pageNo) async {
    loading = true;
    shortModel = await ApiService().subscriptionReelResponse(subUserId, pageNo);
    if (shortModel.status == 200) {
      setPaginationData(
        shortModel.totalRows,
        shortModel.totalPage,
        shortModel.currentPage,
        shortModel.morePage,
      );
      if (shortModel.result != null && (shortModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (shortModel.result?.length ?? 0); i++) {
          shortList?.add(shortModel.result?[i] ?? short.Result());
        }
        final Map<int, short.Result> postMap = {};
        shortList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        shortList = postMap.values.toList();
        setLoadMore(false);
      }
    }
    loading = false;
    notifyListeners();
  }

  /* Subscription Feed content */
  Future<void> getSubscriptionFeed(dynamic subUserId, dynamic pageNo) async {
    isFeedLoading = true;
    postModel = await ApiService().subscriptionFeedResponse(subUserId, pageNo);
    if (postModel.status == 200) {
      setFeedPaginationData(
        postModel.totalRows,
        postModel.totalPage,
        postModel.currentPage,
        postModel.morePage,
      );
      if (postModel.result != null && (postModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (postModel.result?.length ?? 0); i++) {
          feedList?.add(postModel.result?[i] ?? feed.Result());
        }
        setFeedLoadMore(false);
      }
    }
    isFeedLoading = false;
    notifyListeners();
  }

  /* Load More ProgressBar */
  Future<void> getUserHighlightContent(String userId) async {
    highlightLoading =
        (userHighlightContentModel.status == 200 &&
            (userHighlightContentModel.result?.length ?? 0) > 0)
        ? false
        : true;
    userHighlightContentModel = await ApiService().userHighlightContent(userId);
    highlightLoading = false;
    notifyListeners();
  }

  void setFeedLoadMore(dynamic loadMore) {
    feedLoadMore = loadMore;
    notifyListeners();
  }

  void setFeedPaginationData(
    int? totalFeedRows,
    int? totalFeedPage,
    int? currentFeedPage,
    bool? isMoreFeed,
  ) {
    this.currentFeedPage = currentFeedPage;
    this.totalFeedRows = totalFeedRows;
    this.totalFeedPage = totalFeedPage;
    this.isMoreFeed = isMoreFeed;
    notifyListeners();
  }

  /* User Ads content Data */

  List<ads.Result>? userAdsList = [];

  Future<void> getUserAdsContent(dynamic userId, pageNo) async {
    loading = true;
    userAdsModel = await ApiService().userAdsResponse(userId, pageNo);

    if (userAdsModel.status == 200) {
      setPaginationData(
        userAdsModel.totalRows,
        userAdsModel.totalPage,
        userAdsModel.currentPage,
        userAdsModel.morePage,
      );
      if (userAdsModel.result != null &&
          (userAdsModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (userAdsModel.result?.length ?? 0); i++) {
          userAdsList?.add(userAdsModel.result?[i] ?? ads.Result());
        }
        final Map<int, ads.Result> postMap = {};
        userAdsList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        userAdsList = postMap.values.toList();
        setLoadMore(false);
      }
    }
    loading = false;
    notifyListeners();
  }

  /* Profile Videos (main Videos module, filtered by profile owner) */
  feed.FeedModel videoModel = feed.FeedModel();
  List<feed.Result> videoList = [];
  bool videoLoading = false;
  bool videoLoadMore = false;
  int? currentVideoPage;
  int? totalVideoPage;
  bool? isMoreVideoPage;

  Future<void> getUserVideos(dynamic userId, dynamic pageNo) async {
    videoLoading = pageNo.toString() == '1' && videoList.isEmpty;
    videoModel = await ApiService().userVideoResponse(userId, pageNo);

    if (videoModel.status == 200) {
      currentVideoPage = videoModel.currentPage;
      totalVideoPage = videoModel.totalPage;
      isMoreVideoPage = videoModel.morePage;

      for (final post in videoModel.result ?? <feed.Result>[]) {
        final hasVideo = post.feedContent?.any(
              (content) =>
                  content.contentType == 2 &&
                  (content.video?.isNotEmpty ?? false),
            ) ??
            false;
        if (hasVideo && !videoList.any((item) => item.id == post.id)) {
          videoList.add(post);
        }
      }
    }
    videoLoading = false;
    videoLoadMore = false;
    notifyListeners();
  }

  void setVideoLoadMore(bool value) {
    videoLoadMore = value;
    notifyListeners();
  }

  void clearProfileVideos() {
    videoModel = feed.FeedModel();
    videoList.clear();
    videoLoading = false;
    videoLoadMore = false;
    currentVideoPage = null;
    totalVideoPage = null;
    isMoreVideoPage = false;
  }

  /* Gift */
  List<fetchgift.Result>? giftList = [];
  bool giftloadMore = false, giftloading = false;
  int? totalGiftRows, totalGiftPage, currentGiftPage;
  bool? isGiftMorePage;
  Future<void> fetchGift(dynamic userId, pageNo) async {
    giftloading = true;
    fetchGiftModel = await ApiService().getUserGift(userId, pageNo);
    if (fetchGiftModel.status == 200) {
      setGiftPaginationData(
        fetchGiftModel.totalRows,
        fetchGiftModel.totalPage,
        fetchGiftModel.currentPage,
        fetchGiftModel.morePage,
      );

      if (fetchGiftModel.result != null &&
          (fetchGiftModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (fetchGiftModel.result?.length ?? 0); i++) {
          giftList?.add(fetchGiftModel.result?[i] ?? fetchgift.Result());
        }
        final Map<int, fetchgift.Result> postMap = {};
        giftList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        giftList = postMap.values.toList();

        setGiftLoadMore(false);
      }
    }
    giftloading = false;
    notifyListeners();
  }

  void setGiftPaginationData(
    int? totalRows,
    int? totalPage,
    int? currentPage,
    bool? morePage,
  ) {
    currentGiftPage = currentPage;
    totalGiftRows = totalRows;
    totalGiftPage = totalPage;
    isGiftMorePage = morePage;
    notifyListeners();
  }

  void setGiftLoadMore(bool giftloadMore) {
    this.giftloadMore = giftloadMore;
    notifyListeners();
  }

  void setTabClick(bool value) {
    tabClick = value;
    printLog("tabClick: $tabClick");
    notifyListeners();
  }

  void clearSubContent() {
    postModel = feed.FeedModel();
    shortModel = short.ShortModel();
    feedList = [];
    feedList?.clear();
    shortList = [];
    shortList?.clear();
    loading = false;
    pageIndex = 0;
    /* Feed */
    currentFeedPage;
    totalFeedPage;
    totalFeedRows;
    isMoreFeed = false;
    isFeedLoading = false;
    feedLoadMore = false;
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage = false;
  }

  void clearContent() {
    postModel = feed.FeedModel();
    shortModel = short.ShortModel();
    feedList = [];
    feedList?.clear();
    shortList = [];
    shortList?.clear();
    loading = false;
    pageIndex = 0;
    subscriptionTabType = "reel";
    /* Feed */
    currentFeedPage;
    totalFeedPage;
    totalFeedRows;
    isMoreFeed = false;
    isFeedLoading = false;
    feedLoadMore = false;
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage = false;
    clearProfileVideos();
    fetchGiftModel = fetchgift.UserGiftModel();
    giftList = [];
    giftList?.clear();
    giftloadMore = false;
    giftloading = false;
    totalGiftRows;
    totalGiftPage;
    currentGiftPage;
    isGiftMorePage;
  }

  void clearProvider() {
    pageIndex = 0;
    tabClick = false;
    profileModel = ProfileModel();
    loading = false;
    profileloading = false;
    position = 0;
    successModel = SuccessModel();
    deletecontentLoading = false;
    deleteItemIndex = -1;
    postModel = feed.FeedModel();
    shortModel = short.ShortModel();
    userAdsModel = ads.UserAdsModel();
    feedList = [];
    feedList?.clear();
    shortList = [];
    shortList?.clear();
    userAdsList = [];
    userAdsList?.clear();
    /* Feed */
    currentFeedPage;
    totalFeedPage;
    totalFeedRows;
    isMoreFeed = false;
    isFeedLoading = false;
    feedLoadMore = false;
    highlightLoading = false;
    userHighlightContentModel = UserHighlightContentModel();
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage = false;
    clearProfileVideos();
    fetchGiftModel = fetchgift.UserGiftModel();
    giftList = [];
    giftList?.clear();
    giftloadMore = false;
    giftloading = false;
    totalGiftRows;
    totalGiftPage;
    currentGiftPage;
    isGiftMorePage;
    /* User Data */
    userListModel = UserListModel();

    loadingSuggestion = false;
  }
}
