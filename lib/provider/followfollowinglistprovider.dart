import '/model/profilemodel.dart';
import '/model/successmodel.dart';
import '/model/userlistmodel.dart' as follow;
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class FollowFollowingListProvider extends ChangeNotifier {
  follow.UserListModel userListModel = follow.UserListModel();
  SuccessModel successModel = SuccessModel();
  int position = 0;
  ProfileModel profileModel = ProfileModel();

  List<follow.Result>? userList = [];
  bool loading = false;
  bool loadMore = false;

  void changeTab(dynamic index) {
    position = index;
    notifyListeners();
  }

  Future<void> getprofile(dynamic toUserId) async {
    profileModel = await ApiService().profile(toUserId);

    notifyListeners();
  }

  Future<void> getFollow(String userId, pageNo) async {
    loading = true;
    userListModel = await ApiService().followListResponse(userId, pageNo);
    if (userListModel.status == 200) {
      setPagination(
        userListModel.totalRows,
        userListModel.totalPage,
        userListModel.currentPage,
        userListModel.morePage,
      );
      if (userListModel.result != null &&
          (userListModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (userListModel.result?.length ?? 0); i++) {
          userList?.add(userListModel.result?[i] ?? follow.Result());
        }
        final Map<int, follow.Result> postMap = {};
        userList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        userList = postMap.values.toList();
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

  /*  Pagination start */
  int? totalRows, totalPage, currentPage;
  bool? isMorePage;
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

  /* Following data */
  Future<void> getFollowing(String userId, pageNo) async {
    loading = true;
    userListModel = await ApiService().followingListResponse(userId, pageNo);
    if (userListModel.status == 200) {
      setPagination(
        userListModel.totalRows,
        userListModel.totalPage,
        userListModel.currentPage,
        userListModel.morePage,
      );
      if (userListModel.result != null &&
          (userListModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (userListModel.result?.length ?? 0); i++) {
          userList?.add(userListModel.result?[i] ?? follow.Result());
        }
        final Map<int, follow.Result> postMap = {};
        userList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        userList = postMap.values.toList();
        setLoadMore(false);
      }
    }
    loading = false;
    notifyListeners();
  }

  void providerNoti() {
    notifyListeners();
  }

  void clearContent() {
    userListModel = follow.UserListModel();
    successModel = SuccessModel();
    userList = [];
    userList?.clear();
    loading = false;
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage;
  }

  void clearProvider() {
    position = 0;
    userListModel = follow.UserListModel();
    successModel = SuccessModel();
    userList = [];
    userList?.clear();
    loading = false;
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage;
  }
}
