import '/model/successmodel.dart';
import '/utils/utils.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class ReportReasonProvider extends ChangeNotifier {
  SuccessModel successModel = SuccessModel();
  bool isReportAdd = false;
  String? reportUserId, contentId, contentType;

  void setName({String? repUserId, conId}) {
    reportUserId = repUserId;
    contentId = conId;
    printLog("My content and to user id is $conId --=== $repUserId");
    notifyListeners();
  }

  void setReportAdd(dynamic isLoading) {
    isReportAdd = isLoading;
    notifyListeners();
  }

  Future<void> getAddReportAdd(
    dynamic reportUserId,
    reelsId,
    message,
    type,
  ) async {
    setReportAdd(true);
    if (type == "short") {
      successModel = await ApiService().addReelReport(
        reportUserId,
        reelsId,
        message,
      );
    } else {
      successModel = await ApiService().addFeedReport(
        reportUserId,
        reelsId,
        message,
      );
    }
    setReportAdd(false);
  }

  void clearProvider() {
    successModel = SuccessModel();

    isReportAdd = false;

    reportUserId;
    contentId;
    contentType;
  }
}
