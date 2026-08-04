import '/model/getnotificationmodel.dart';
import '/model/successmodel.dart';
import '/utils/utils.dart';
import 'package:flutter/material.dart';
import '/webservice/apiservice.dart';

class NotificationProvider extends ChangeNotifier {
  GetNotificationModel getNotificationModel = GetNotificationModel();
  SuccessModel successModel = SuccessModel();
  int position = 0;
  bool isNotification = false;
  bool readnotificationloading = false;

  List<Result>? notificationList = [];
  bool loadmore = false, loading = false;
  int? totalRows, totalPage, currentPage;
  bool? isMorePage;

  Future<void> getNotification(dynamic pageNo) async {
    loading = true;
    getNotificationModel = await ApiService().notification(pageNo);
    if (getNotificationModel.status == 200) {
      setPaginationData(
        getNotificationModel.totalRows,
        getNotificationModel.totalPage,
        getNotificationModel.currentPage,
        getNotificationModel.morePage,
      );

      if (getNotificationModel.result != null &&
          (getNotificationModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (getNotificationModel.result?.length ?? 0); i++) {
          notificationList?.add(getNotificationModel.result?[i] ?? Result());
        }
        final Map<int, Result> postMap = {};
        notificationList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        notificationList = postMap.values.toList();

        setLoadMore(false);
      }
    }
    loading = false;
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

  void setLoadMore(bool loadmore) {
    this.loadmore = loadmore;
    notifyListeners();
  }


  Future<void> markAsRead(dynamic index, notificationId) async {
    if (index is int && index >= 0 && index < (notificationList?.length ?? 0)) {
      notificationList?[index].status = 0;
      notifyListeners();
    }
    successModel = await ApiService().readNotification(notificationId);
  }

  Future<void> getReadNotification(dynamic index, notificationId) async {
    notificationList?.removeAt(index);
    notifyListeners();
    successModel = await ApiService().readNotification(notificationId);
  }

  void setReadNotificationLoading(dynamic isSending) {
    printLog("isSending ==> $isSending");
    readnotificationloading = isSending;
    notifyListeners();
  }

  Future<bool> respondToCollaboration({
    required int index,
    required String invitationId,
    required bool accept,
  }) async {
    setReadNotificationLoading(true);
    try {
      successModel = await ApiService().respondCollaborationInvitation(
        invitationId: invitationId,
        accept: accept,
      );
      if (successModel.status == 200) {
        final item = notificationList?[index];
        item?.collaborationStatus = accept ? 'accepted' : 'declined';
        notifyListeners();
        return true;
      }
      return false;
    } finally {
      setReadNotificationLoading(false);
    }
  }

  void clearProvider() {
    getNotificationModel = GetNotificationModel();
    loading = false;
    position = 0;
    notificationList = [];
    notificationList?.clear();
    loadmore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage;
  }
}
