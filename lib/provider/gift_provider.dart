import 'dart:async';

import '/model/profilemodel.dart';
import '/utils/constant.dart';
import '/utils/utils.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';
import '/model/successmodel.dart';
import '/livestream/fetchgiftmodel.dart' as fetchgift;

class GiftProvider extends ChangeNotifier {
  SuccessModel successModel = SuccessModel();
  ProfileModel profileModel = ProfileModel();

  Future<void> getProfile() async {
    profileModel = await ApiService().profile(Constant.userID);
    notifyListeners();
  }

  String? giftId, giftCoin, gifIndex, gifImage;
  /* Fetch All Gift Field */
  String? giftShow = "";
  int? giftIndex = -1;
  Timer? timer;
  fetchgift.FetchGiftModel fetchGiftModel = fetchgift.FetchGiftModel();
  List<fetchgift.Result>? giftList = [];
  bool giftloadMore = false, giftloading = false;
  int? totalGiftRows, totalGiftPage, currentGiftPage;
  bool? isGiftMorePage;

  void setGiftId(String id, coin, index, image) {
    giftId = id;
    giftCoin = coin;
    gifIndex = index;
    gifImage = image;
    printLog("my gift image url $gifImage");
    notifyListeners();
  }

  /*  Fetch All Gift Start */
  void showGiftFor({
    required int index,
    required String url,
    Duration duration = const Duration(seconds: 4),
  }) {
    // Set current gift
    giftIndex = index;
    giftShow = url;
    notifyListeners();

    // Reset any previous timer
    timer?.cancel();
    timer = Timer(duration, () {
      // Auto-hide after the duration
      giftIndex = null;
      giftShow = null;
      notifyListeners();
    });
  }

  void hideGiftNow() {
    timer?.cancel();
    giftIndex = null;
    giftShow = null;
    notifyListeners();
  }

  /* Gift buy api */
  Future<void> getGiftAdd(
    dynamic giftId,
    coin,
    toUserId,
    contentType,
    contentId,
  ) async {
    successModel = await ApiService().buyGift(
      giftId,
      coin,
      toUserId,
      contentType,
      contentId,
    );
    notifyListeners();
  }

  Future<void> fetchGift(dynamic pageNo) async {
    giftloading = true;
    fetchGiftModel = await ApiService().getGift(pageNo);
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

  void setGiftLoadMore(dynamic giftloadMore) {
    this.giftloadMore = giftloadMore;
    notifyListeners();
  }

  void clearProvider() {
    fetchGiftModel = fetchgift.FetchGiftModel();
    successModel = SuccessModel();
    profileModel = ProfileModel();
    timer?.cancel();
    giftIndex = -1;
    giftShow = "";
    timer = null;
    giftList = [];
    giftList?.clear();
    giftloadMore = false;
    giftloading = false;
    totalGiftRows;
    totalGiftPage;
    currentGiftPage;
    isGiftMorePage;
    giftId = "";
    giftCoin = "";
    gifIndex = "";
    gifImage = "";
  }

  void clearGift() {
    giftIndex = -1;
    giftShow = "";
    timer = null;
    timer?.cancel();
    giftId = "";
    giftCoin = "";
    gifIndex = "";
    gifImage = "";
  }
}
