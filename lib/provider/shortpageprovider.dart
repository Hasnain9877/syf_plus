import 'dart:async';

import '/model/shortmodel.dart' as common;
import '/model/search_model.dart' as search;
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class ShortPageProvider extends ChangeNotifier {
  int? totalRows, totalPage, currentPage;
  bool? morePage;
  /* Common Short */
  common.ShortModel commonShortModel = common.ShortModel();
  List<search.Result>? searchList = [];

  search.SearchModel searchReel = search.SearchModel();
  List<common.Result>? commonShortList = [];

  bool loading = false;

  int contentIndex = 0;
  String? contentId = '';

  void setIndexId(int index, id) {
    contentIndex = index;
    contentId = id;
    notifyListeners();
  }

  /* Common api call */

  Future<void> getCommonApi(
    dynamic type,
    userId,
    hashtagId,
    pageNo,
    name, {
    reelId,
  }) async {
    loading = true;

    if (type == "profile_short") {
      commonShortModel = await ApiService().userReelListResponse(
        userId,
        pageNo,
      );
    } else if (type == "bookmark_short") {
      commonShortModel = await ApiService().bookmarkContentResponse(
        "2",
        pageNo,
      );
    } else if (type == "insta") {
      commonShortModel = await ApiService().shrotslist(
        "1",
        pageNo,
        reelId: reelId,
      );
    } else if (type == "hastag") {
      commonShortModel = await ApiService().hastageReelResponse(
        hashtagId,
        pageNo,
      );
    } else if (type == "subscription_reel") {
      commonShortModel = await ApiService().subscriptionReelResponse(
        userId,
        pageNo,
      );
    } else {
      commonShortModel = await ApiService().musicByReelResponse(reelId, pageNo);
    }

    if (commonShortModel.status == 200) {
      setPaginationData(
        commonShortModel.totalRows,
        commonShortModel.totalPage,
        commonShortModel.currentPage,
        commonShortModel.morePage,
      );

      if (commonShortModel.result != null &&
          (commonShortModel.result?.length ?? 0) > 0) {
        // ✅ Add new data safely
        for (var i = 0; i < (commonShortModel.result?.length ?? 0); i++) {
          commonShortList?.add(commonShortModel.result?[i] ?? common.Result());
        }

        // ✅ Deduplicate safely
        final Map<int, common.Result> postMap = {};
        commonShortList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        commonShortList = postMap.values.toList();
      }
    }

    loading = false;
    notifyListeners();
  }

  Future<void> getSearchReelAPi(dynamic pageNo, name) async {
    loading = true;

    searchReel = await ApiService().searchReelResponse(name, "2", pageNo);

    if (searchReel.status == 200) {
      setPaginationData(
        searchReel.totalRows,
        searchReel.totalPage,
        searchReel.currentPage,
        searchReel.morePage,
      );

      if (searchReel.result != null && (searchReel.result?.length ?? 0) > 0) {
        // ✅ Add new data safely
        for (var i = 0; i < (searchReel.result?.length ?? 0); i++) {
          searchList?.add(searchReel.result?[i] ?? search.Result());
        }

        // ✅ Deduplicate safely
        final Map<int, search.Result> postMap = {};
        searchList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        searchList = postMap.values.toList();
      }
    }

    loading = false;
    notifyListeners();
  }

  /* Search Instarame widget APi */
  Future<void> getReelById(
    dynamic type,
    pageNo, {
    reelId,
    latitude,
    longitude,
  }) async {
    loading = true;
    commonShortModel = await ApiService().shrotslist(
      type,
      pageNo,
      latitude: latitude,
      longitude: longitude,
      reelId: reelId,
    );
    if (commonShortModel.status == 200) {
      setPaginationData(
        commonShortModel.totalRows,
        commonShortModel.totalPage,
        commonShortModel.currentPage,
        commonShortModel.morePage,
      );
      if (commonShortModel.result != null &&
          (commonShortModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (commonShortModel.result?.length ?? 0); i++) {
          commonShortList?.add(commonShortModel.result?[i] ?? common.Result());
        }
      }
    }
    loading = false;
    notifyListeners();
  }

  void setPaginationData(
    int? totalRows,
    totalPage,
    currentPage,
    bool? morePage,
  ) {
    this.currentPage = currentPage;
    this.totalRows = totalRows;
    this.totalPage = totalPage;
    this.morePage = morePage;
    notifyListeners();
  }
  /* END Reel */

  /* Clear Provider And Perticular Array */
  void clearProvider() {
    loading = false;
    searchReel = search.SearchModel();
    searchList = [];
    searchList?.clear();

    commonShortList?.clear();
    commonShortList = [];
    commonShortModel = common.ShortModel();
    contentIndex = 0;
    contentId = '';
    totalRows;
    totalPage;
    currentPage;
    morePage = false;
  }
}
