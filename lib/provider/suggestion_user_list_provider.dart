import '/model/successmodel.dart';
import '/model/userlistmodel.dart' as user;
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class SuggestionUserListProvider extends ChangeNotifier {
  user.UserListModel userListModel = user.UserListModel();
  SuccessModel successModel = SuccessModel();
  List<user.Result>? suggestionUserList = [];

  bool loadingSuggestion = false, loadMoreSuggestion = false;
  int? totalSuggestionyRows, totalSuggestionPage, currentSuggestionPage;
  bool? isSuggestionMorePage;

  Future<void> getSuggestion(dynamic pageNo, {removeUserId}) async {
    loadingSuggestion = true;
    userListModel = await ApiService().suggestionUserList(removeUserId, pageNo);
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
  } /* Suggestion followers  */

  Future<void> getSuggestionFollowUnFollow(dynamic position, toUserId) async {
    suggestionUserList?.removeAt(position);
    notifyListeners();
    successModel = await ApiService().followUnfollow(toUserId);
  }

  Future<void> getRemoveUser(dynamic pageNo, position, {removeUserId}) async {
    suggestionUserList?.removeAt(position);
    notifyListeners();
    userListModel = await ApiService().suggestionUserList(removeUserId, pageNo);
  }

  void clearProvider() {
    userListModel = user.UserListModel();
    successModel = SuccessModel();
    suggestionUserList = [];
    suggestionUserList?.clear();
    loadingSuggestion = false;
    loadMoreSuggestion = false;
    totalSuggestionyRows;
    totalSuggestionPage;
    currentSuggestionPage;
    isSuggestionMorePage = false;
  }
}
