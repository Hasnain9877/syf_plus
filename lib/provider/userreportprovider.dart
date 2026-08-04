import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';
import '/model/userreportmodel.dart' as report;

class UserReportProvider extends ChangeNotifier {
  String reportType = "1";

  void setTab(dynamic value) {
    reportType = value;
    notifyListeners();
  }

  /* Report Reason List Field */
  report.UserReportModel userReportModel = report.UserReportModel();
  int? reporttotalRows, reporttotalPage, reportcurrentPage;
  bool? reportmorePage;
  List<report.Result>? reportReasonList = [];
  bool contentreportloading = false, contentreportloadmore = false;

  Future<void> getReportReason(dynamic type, pageNo) async {
    contentreportloading = true;
    userReportModel = await ApiService().userReportResponse(type, pageNo);
    if (userReportModel.status == 200) {
      setReportReasonPaginationData(
        userReportModel.totalRows,
        userReportModel.totalPage,
        userReportModel.currentPage,
        userReportModel.morePage,
      );
      if (userReportModel.result != null &&
          (userReportModel.result?.length ?? 0) > 0) {
        for (var i = 0; i < (userReportModel.result?.length ?? 0); i++) {
          reportReasonList?.add(userReportModel.result?[i] ?? report.Result());
        }
        final Map<int, report.Result> postMap = {};
        reportReasonList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        reportReasonList = postMap.values.toList();
        setReportReasonLoadMore(false);
      }
    }
    contentreportloading = false;
    notifyListeners();
  }

  void setReportReasonPaginationData(
    int? reporttotalRows,
    int? reporttotalPage,
    int? reportcurrentPage,
    bool? reportmorePage,
  ) {
    this.reportcurrentPage = reportcurrentPage;
    this.reporttotalRows = reporttotalRows;
    this.reporttotalPage = reporttotalPage;
    reportmorePage = reportmorePage;
    notifyListeners();
  }

  void setReportReasonLoadMore(dynamic contentreportloadmore) {
    this.contentreportloadmore = contentreportloadmore;
    notifyListeners();
  }

  void clearContent() {
    userReportModel = report.UserReportModel();
    reporttotalRows;
    reporttotalPage;
    reportcurrentPage;
    reportmorePage = false;
    reportReasonList = [];
    reportReasonList?.clear();
    contentreportloading = false;
    contentreportloadmore = false;
  }

  void clearProvider() {
    reportType = "1";
    userReportModel = report.UserReportModel();
    reporttotalRows;
    reporttotalPage;
    reportcurrentPage;
    reportmorePage = false;
    reportReasonList = [];
    reportReasonList?.clear();
    contentreportloading = false;
    contentreportloadmore = false;
  }
}
