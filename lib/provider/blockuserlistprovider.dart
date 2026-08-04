import '/model/successmodel.dart';
import '/model/userblockmodel.dart' as block;
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class BlockUserListProvider extends ChangeNotifier {
  block.UserBlockModel userBlockModel = block.UserBlockModel();
  SuccessModel successModel = SuccessModel();

  List<block.Result>? blockList = [];
  bool loading = false;

  /* Post Pagination */
  bool loadMore = false;
  int? totalRows, totalPage, currentPage;
  bool? isMorePage;

  Future<void> getFeed(dynamic pageNo) async {
    loading = true;
    userBlockModel = await ApiService().getBlockuserResponse(pageNo);
    if (userBlockModel.status == 200) {
      setPagination(
        userBlockModel.totalRows,
        userBlockModel.totalPage,
        userBlockModel.currentPage,
        userBlockModel.morePage,
      );
      if (userBlockModel.result != null &&
          (userBlockModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (userBlockModel.result?.length ?? 0); i++) {
          blockList?.add(userBlockModel.result?[i] ?? block.Result());
        }
        final Map<int, block.Result> postMap = {};
        blockList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        blockList = postMap.values.toList();
        setLoadMore(false);
      }
    }
    loading = false;
    notifyListeners();
  }

  void setLoadMore(bool loadMore) {
    this.loadMore = loadMore;
    notifyListeners();
  }

  void setPagination(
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

  Future<void> getAddUnBlockUser(dynamic index, blockUserId) async {
    blockList?.removeAt(index);
    notifyListeners();
    successModel = await ApiService().addBlockuserResponse(blockUserId);
  }

  void clearProvider() {
    userBlockModel = block.UserBlockModel();
    successModel = SuccessModel();
    blockList = [];
    blockList?.clear();
    loading = false;

    /* Pagination */
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage = false;
  }
}
