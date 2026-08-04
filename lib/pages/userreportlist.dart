import '/provider/userreportprovider.dart';
import '/utils/color.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

class UserReportList extends StatefulWidget {
  const UserReportList({super.key});

  @override
  State<UserReportList> createState() => _UserReportListState();
}

class _UserReportListState extends State<UserReportList> {
  UserReportProvider feedProvider = UserReportProvider();
  final ScrollController _reportScrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    feedProvider = Provider.of<UserReportProvider>(context, listen: false);
    _reportScrollController.addListener(_reportScrollListener);
    _fetchAllReportReason(feedProvider.reportType, 0);
  }

  void _reportScrollListener() {
    if (!_reportScrollController.hasClients) return;
    if (_reportScrollController.offset >=
            _reportScrollController.position.maxScrollExtent &&
        !_reportScrollController.position.outOfRange &&
        (feedProvider.reportcurrentPage ?? 0) <
            (feedProvider.reporttotalPage ?? 0)) {
      feedProvider.setReportReasonLoadMore(true);
      _fetchAllReportReason(
        feedProvider.reportType,
        feedProvider.reportcurrentPage ?? 0,
      );
    }
  }

  Future<void> _fetchAllReportReason(dynamic type, int? nextPage) async {
    await feedProvider.getReportReason(type, (nextPage ?? 0) + 1);
  }

  @override
  void dispose() {
    feedProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(context, "user_report_list", true),
      body: Consumer<UserReportProvider>(
        builder: (context, feedprovider, child) {
          return Column(
            crossAxisAlignment: .start,
            spacing: 20,
            children: [
              buildTab(),
              Expanded(child: _buildData()),
            ],
          );
        },
      ),
    );
  }

  /* Tab Data */
  Widget buildTab() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: black,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: tabData(
              () {
                feedProvider.setTab("1");
                feedProvider.clearContent();
                _fetchAllReportReason(feedProvider.reportType, 0);
              },
              "feeds",
              "1",
            ),
          ),
          Expanded(
            child: tabData(
              () {
                feedProvider.setTab("2");
                feedProvider.clearContent();
                _fetchAllReportReason(feedProvider.reportType, 0);
              },
              "reels",
              "2",
            ),
          ),
        ],
      ),
    );
  }

  Widget tabData(VoidCallback onTap, title, count) {
    return InkWell(
      onTap: onTap,
      splashColor: transparent,
      focusColor: transparent,
      hoverColor: transparent,
      highlightColor: transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: feedProvider.reportType == count ? colorPrimary : transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: MyText(
          color: white,
          text: title ?? "",
          textalign: TextAlign.left,
          fontsizeNormal: Dimens.textMedium,
          multilanguage: true,
          maxline: 2,
          fontwaight: FontWeight.w400,
          overflow: TextOverflow.ellipsis,
          fontstyle: FontStyle.normal,
        ),
      ),
    );
  }

  Widget _buildData() {
    if (feedProvider.contentreportloading &&
        !feedProvider.contentreportloadmore) {
      return _shimmer();
    } else {
      if (feedProvider.reportReasonList != null &&
          (feedProvider.reportReasonList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          controller: _reportScrollController,
          padding: const EdgeInsets.fromLTRB(10, 15, 10, 15),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildReportData(),
              if (feedProvider.contentreportloadmore)
                SizedBox(height: 50, child: Utils.pageLoader(context))
              else
                const SizedBox.shrink(),
            ],
          ),
        );
      } else {
        return NoData();
      }
    }
  }

  Widget _buildReportData() {
    return ResponsiveGridList(
      minItemWidth: 400,
      minItemsPerRow: 1,
      maxItemsPerRow: 2,
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        scrollDirection: Axis.vertical,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
      ),
      children: List.generate(feedProvider.reportReasonList?.length ?? 0, (
        index,
      ) {
        final reportList = feedProvider.reportReasonList?[index];
        return Column(
          crossAxisAlignment: .start,
          spacing: 10,
          mainAxisAlignment: .start,
          children: [
            feedProvider.reportType == "1"
                ? Wrap(
                    direction: Axis.horizontal,
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(
                      reportList?.feedContent?.length ?? 0,
                      (feedContent) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: MyNetworkImage(
                            imagePath:
                                reportList?.feedContent?[feedContent].image ??
                                "",
                            fit: BoxFit.fill,
                            height: 200,
                            width: MediaQuery.sizeOf(context).width,
                          ),
                        );
                      },
                    ),
                  )
                : MyNetworkImage(
                    imagePath: reportList?.reelsImage ?? "",
                    fit: BoxFit.fill,
                    height: 200,
                    width: MediaQuery.sizeOf(context).width,
                  ),
            MyText(
              color: white,
              multilanguage: false,
              text: feedProvider.reportType == "1"
                  ? reportList?.feedTitle ?? ""
                  : reportList?.reelsTitle ?? "",
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textTitle,
              maxline: 2,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
            MyText(
              color: colorPrimary,
              multilanguage: false,
              text: reportList?.reportUserName ?? "",
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textMedium,
              maxline: 1,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
            MyText(
              color: white,
              multilanguage: false,
              text: reportList?.userUserName ?? "",
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textMedium,
              maxline: 1,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
            MyText(
              color: white,
              multilanguage: false,
              text: reportList?.message ?? "",
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textMedium,
              maxline: 2,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
            index == (feedProvider.reportReasonList?.length ?? 0) - 1
                ? const SizedBox.shrink()
                : Utils.buildGradLine(),
          ],
        );
      }),
    );
  }

  Widget _shimmer() {
    return ResponsiveGridList(
      minItemWidth: 400,
      minItemsPerRow: 1,
      maxItemsPerRow: 2,
      horizontalGridMargin: 14,
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        scrollDirection: Axis.vertical,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
      ),
      children: List.generate(10, (index) {
        return Column(
          crossAxisAlignment: .start,
          spacing: 10,
          mainAxisAlignment: .start,
          children: [
            CustomWidget.roundcorner(
              height: 200,
              width: MediaQuery.sizeOf(context).width,
            ),
            CustomWidget.roundcorner(
              height: 10,
              width: MediaQuery.sizeOf(context).width,
            ),
            CustomWidget.roundcorner(
              height: 10,
              width: MediaQuery.sizeOf(context).width * 0.2,
            ),
            CustomWidget.roundcorner(
              height: 10,
              width: MediaQuery.sizeOf(context).width * 0.2,
            ),
            CustomWidget.roundcorner(
              height: 10,
              width: MediaQuery.sizeOf(context).width,
            ),
            Utils.buildGradLine(),
          ],
        );
      }),
    );
  }
}
