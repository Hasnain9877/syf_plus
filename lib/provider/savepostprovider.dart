import 'package:flutter/material.dart';
import '/model/successmodel.dart';
import '/model/ads_bookmark_model.dart' as ads;
import '/model/feedmodel.dart' as feed;
import '/model/shortmodel.dart' as short;
import '/webservice/apiservice.dart';

class SavePostProvider extends ChangeNotifier {
  SuccessModel successModel = SuccessModel();

  String? indexValue = "1";
  bool loading = false;
  bool loadMore = false;
  int? totalRows, totalPage, currentPage;
  bool? isMorePage;

  void setIndex(String value) {
    indexValue = value;

    notifyListeners();
  }

  /* Reel content api */

  short.ShortModel shortModel = short.ShortModel();
  List<short.Result>? shortList = [];

  Future<void> getReel(dynamic contentType, pageNo) async {
    loading = true;

    shortModel = await ApiService().bookmarkContentResponse(
      contentType,
      pageNo,
    );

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

  Future<void> getChallenge(dynamic contentType, pageNo) async {
    loading = true;

    shortModel = await ApiService().bookmarkContentResponse(
      contentType,
      pageNo,
    );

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

  /* Feed content api */

  feed.FeedModel postModel = feed.FeedModel();
  List<feed.Result>? feedList = [];

  Future<void> getFeed(dynamic contentType, pageNo) async {
    loading = true;
    postModel = await ApiService().bookmarkContentResponse(contentType, pageNo);

    if (postModel.status == 200) {
      setPaginationData(
        postModel.totalRows,
        postModel.totalPage,
        postModel.currentPage,
        postModel.morePage,
      );
      if (postModel.result != null && (postModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (postModel.result?.length ?? 0); i++) {
          feedList?.add(postModel.result?[i] ?? feed.Result());
        }
        final Map<int, feed.Result> postMap = {};
        feedList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        feedList = postMap.values.toList();
        setLoadMore(false);
      }
    }
    loading = false;
    notifyListeners();
  }
  /* Ads api */

  /* Reel content api */

  ads.AdsBookmarkModel adsBookmarkModel = ads.AdsBookmarkModel();
  List<ads.Result>? adsList = [];

  Future<void> getAds(dynamic contentType, pageNo) async {
    loading = true;
    adsBookmarkModel = await ApiService().bookmarkContentResponse(
      contentType,
      pageNo,
    );

    if (adsBookmarkModel.status == 200) {
      setPaginationData(
        adsBookmarkModel.totalRows,
        adsBookmarkModel.totalPage,
        adsBookmarkModel.currentPage,
        adsBookmarkModel.morePage,
      );
      if (adsBookmarkModel.result != null &&
          (adsBookmarkModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (adsBookmarkModel.result?.length ?? 0); i++) {
          adsList?.add(adsBookmarkModel.result?[i] ?? ads.Result());
        }
        final Map<int, ads.Result> postMap = {};
        adsList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        adsList = postMap.values.toList();
        setLoadMore(false);
      }
    }
    loading = false;
    notifyListeners();
  }

  /* Load More ProgressBar */

  void setLoadMore(bool loadMore) {
    this.loadMore = loadMore;
    notifyListeners();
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

  void clearContent() {
    postModel = feed.FeedModel();
    shortModel = short.ShortModel();
    adsBookmarkModel = ads.AdsBookmarkModel();
    loading = false;
    adsList = [];
    adsList?.clear();
    feedList = [];
    feedList?.clear();
    shortList = [];
    shortList?.clear();
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage = false;
  }

  void clearProvider() {
    indexValue = "1";
    successModel = SuccessModel();
    postModel = feed.FeedModel();
    shortModel = short.ShortModel();
    adsBookmarkModel = ads.AdsBookmarkModel();
    loading = false;
    feedList = [];
    feedList?.clear();
    shortList = [];
    shortList?.clear();
    adsList = [];
    adsList?.clear();
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage = false;
  }

  // Remove item from feed list by ID
  void removeFeedItem(int id) {
    feedList?.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  // Remove item from short list by ID
  void removeShortItem(int id) {
    shortList?.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  // Remove item from ads list by ID
  void removeAdsItem(int id) {
    adsList?.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}
