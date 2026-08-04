import '../model/user_gift_model.dart' as fetchgift;
import '/utils/constant.dart';
import '/webservice/apiservice.dart';

import 'package:flutter/material.dart';

class LevelsProvider extends ChangeNotifier {
  /* Fetch All Gift Field */
  fetchgift.UserGiftModel fetchGiftModel = fetchgift.UserGiftModel();
  List<fetchgift.Result>? giftList = [];
  bool giftloadMore = false, giftloading = false;
  int? totalGiftRows, totalGiftPage, currentGiftPage;
  bool? isGiftMorePage;

  Future<void> fetchGift(dynamic pageNo) async {
    giftloading = true;
    fetchGiftModel = await ApiService().getUserGift(Constant.userID, pageNo);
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

  void clearProvider() {
    /* Gift */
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
}
