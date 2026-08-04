import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:readmore/readmore.dart';

import '../feed/showpostcontent.dart';
import '../provider/bookmark_widget_provider.dart';
import '../provider/comment_provider.dart';
import 'content_widget/follow_unfollow_button.dart';
import 'content_widget/like_widget.dart';
import 'short_pages.dart';
import '/provider/savepostprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/icons/carbon.dart';
import 'package:iconify_flutter/icons/teenyicons.dart';
import 'package:provider/provider.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

class SavePost extends StatefulWidget {
  const SavePost({super.key});

  @override
  State<SavePost> createState() => _SavePostState();
}

class _SavePostState extends State<SavePost> {
  late SavePostProvider savePostProvider;
  late BookmarkWidgetProvider bookmarkWidgetProvider;
  final ScrollController _scrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    savePostProvider = Provider.of<SavePostProvider>(context, listen: false);
    bookmarkWidgetProvider = Provider.of<BookmarkWidgetProvider>(
      context,
      listen: false,
    );
    _scrollController.addListener(_scrollListener);
    fetchFeed(0);
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (savePostProvider.currentPage ?? 0) <
            (savePostProvider.totalPage ?? 0)) {
      savePostProvider.setLoadMore(true);
      if (savePostProvider.indexValue == "1") {
        fetchFeed(savePostProvider.currentPage ?? 0);
      } else if (savePostProvider.indexValue == "2") {
        fetchReel(savePostProvider.currentPage ?? 0);
      } else if (savePostProvider.indexValue == "3" ||
          savePostProvider.indexValue == "4") {
        fetchAds(savePostProvider.currentPage ?? 0);
      } else {
        fetchChallenge(savePostProvider.currentPage ?? 0);
      }
    }
  }

  Future<void> fetchFeed(int? nextPage) async {
    await savePostProvider.getFeed(
      savePostProvider.indexValue ?? "",
      (nextPage ?? 0) + 1,
    );
  }

  Future<void> fetchReel(int? nextPage) async {
    await savePostProvider.getReel(
      savePostProvider.indexValue ?? "",
      (nextPage ?? 0) + 1,
    );
  }

  Future<void> fetchChallenge(int? nextPage) async {
    await savePostProvider.getChallenge(
      savePostProvider.indexValue ?? "",
      (nextPage ?? 0) + 1,
    );
  }

  Future<void> fetchAds(int? nextPage) async {
    await savePostProvider.getAds(
      savePostProvider.indexValue ?? "",
      (nextPage ?? 0) + 1,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    savePostProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(context, "save_post", true),
      body: Consumer2<SavePostProvider, BookmarkWidgetProvider>(
        builder: (context, savePostProvider, bookmarkWidgetProvider, child) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: Column(
              crossAxisAlignment: .start,
              spacing: 20,
              children: [
                buildTab(),
                Expanded(child: buildTabItem()),
                if (savePostProvider.loadMore)
                  Container(
                    alignment: Alignment.center,
                    margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                    child: Utils.pageLoader(context),
                  )
                else
                  const SizedBox.shrink(),
                Utils.showBannerAd(context),
              ],
            ),
          );
        },
      ),
    );
  }

  /* Tab Data */
  Widget buildTab() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: black,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: tabData(
              () {
                savePostProvider.setIndex("1");
                savePostProvider.clearContent();
                fetchFeed(0);
              },
              "feeds",
              "1",
            ),
          ),
          Expanded(
            child: tabData(
              () {
                savePostProvider.setIndex("2");
                savePostProvider.clearContent();
                fetchReel(0);
              },
              "reels",
              "2",
            ),
          ),
          Expanded(
            child: tabData(
              () {
                savePostProvider.setIndex("3");
                savePostProvider.clearContent();
                fetchAds(0);
              },
              "ads",
              "3",
            ),
          ),
          Expanded(
            child: tabData(
              () {
                savePostProvider.setIndex("4");
                savePostProvider.clearContent();
                fetchChallenge(0);
              },
              "4",
              "0",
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
      child: AnimatedContainer(
        duration: Duration(milliseconds: 500),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: savePostProvider.indexValue == count
              ? colorPrimary
              : transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: MyText(
          color: white,
          text: title ?? "",
          textalign: TextAlign.center,
          fontsizeNormal: Dimens.textMedium,
          multilanguage: true,
          maxline: 1,
          fontwaight: FontWeight.w400,
          overflow: TextOverflow.ellipsis,
          fontstyle: FontStyle.normal,
        ),
      ),
    );
  }

  /* Tab data show */
  Widget buildTabItem() {
    return savePostProvider.indexValue == "1"
        ? buildFeed()
        : savePostProvider.indexValue == "2"
        ? buildVideo()
        : savePostProvider.indexValue == "3"
        ? buildAds()
        : buildChallenge();
  }

  /* Video Widget */

  Widget buildVideo() {
    if (savePostProvider.loading && !savePostProvider.loadMore) {
      return videoShimmer();
    } else {
      if (savePostProvider.shortList != null &&
          (savePostProvider.shortList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          controller: _scrollController,
          child: video(),
        );
      } else {
        return NoData();
      }
    }
  }

  Widget video() {
    return MediaQuery.removePadding(
      context: context,
      child: ResponsiveGridList(
        minItemWidth: 120,
        minItemsPerRow: 3,
        maxItemsPerRow: 3,
        horizontalGridMargin: 0,
        horizontalGridSpacing: 10,
        verticalGridSpacing: 14,
        listViewBuilderOptions: ListViewBuilderOptions(
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
        ),
        children: List.generate(savePostProvider.shortList?.length ?? 0, (
          index,
        ) {
          final shortList = savePostProvider.shortList?[index];
          return InkWell(
            splashColor: transparent,
            focusColor: transparent,
            hoverColor: transparent,
            highlightColor: transparent,
            onTap: () {
              Utils.navigatePage(
                context,
                ShortPages(
                  initialIndex: index,
                  shortType: "bookmark_short",
                  userId: Constant.userID ?? "",
                ),
                "2",
              );
            },
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: MyNetworkImage(
                    width: MediaQuery.of(context).size.width,
                    height: 165,
                    fit: BoxFit.cover,
                    imagePath: shortList?.portraitImg ?? "",
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: LinearGradient(
                        colors: [
                          transparent,
                          transparent.withValues(alpha: 0.7),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        tileMode: TileMode.mirror,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: InkWell(
                    onTap: () async {
                      if (Utils.checkLoginUser(context)) {
                        await bookmarkWidgetProvider.toggleBookmark(
                          contentId: shortList?.id.toString() ?? "",
                          type: savePostProvider.indexValue.toString(),
                          onBookmarkChanged: (isBookmarked) {
                            if (!isBookmarked) {
                              savePostProvider.removeShortItem(
                                shortList?.id ?? 0,
                              );
                            }
                          },
                        );
                      }
                    },
                    child: const Icon(Icons.bookmark, size: 20, color: white),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Row(
                    crossAxisAlignment: .start,
                    mainAxisAlignment: .start,
                    spacing: 4,
                    children: [
                      const Icon(Icons.play_arrow, size: 20, color: white),
                      MyText(
                        color: white,
                        text: Utils.kmbGenerator(shortList?.totalView ?? 0),
                        textalign: TextAlign.start,
                        fontsizeNormal: Dimens.textMedium,
                        multilanguage: false,
                        maxline: 2,
                        fontwaight: FontWeight.w500,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget videoShimmer() {
    return MediaQuery.removePadding(
      context: context,
      child: ResponsiveGridList(
        minItemWidth: 120,
        minItemsPerRow: 3,
        maxItemsPerRow: 3,
        horizontalGridMargin: 0,
        horizontalGridSpacing: 10,
        verticalGridSpacing: 14,
        listViewBuilderOptions: ListViewBuilderOptions(
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
        ),
        children: List.generate(10, (index) {
          return Stack(
            children: [
              CustomWidget.roundrectborder(
                width: MediaQuery.of(context).size.width,
                height: 165,
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      colors: [transparent, transparent.withValues(alpha: 0.7)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      tileMode: TileMode.mirror,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                right: 10,
                child: CustomWidget.roundrectborder(width: 80, height: 10),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget buildFeed() {
    if (savePostProvider.loading && !savePostProvider.loadMore) {
      return shimmer();
    } else {
      if (savePostProvider.feedList != null &&
          (savePostProvider.feedList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          controller: _scrollController,
          child: feedItem(),
        );
      } else {
        return NoData();
      }
    }
  }

  Widget feedItem() {
    return ListView.separated(
      separatorBuilder: (context, index) =>
          index == (savePostProvider.feedList?.length ?? 0) - 1
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: 8.0, bottom: 8),
              child: Utils.buildGradLine(),
            ),
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: savePostProvider.feedList?.length ?? 0,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        final feedList = savePostProvider.feedList?[index];
        return Column(
          mainAxisAlignment: .start,
          crossAxisAlignment: .start,
          spacing: 10,
          children: [
            if (feedList?.description != "")
              ReadMoreText(
                feedList?.description.toString() ?? "",
                moreStyle: GoogleFonts.inter(
                  fontSize: Dimens.textMedium,
                  fontStyle: FontStyle.normal,
                  color: gray,
                  fontWeight: FontWeight.w500,
                ),
                lessStyle: GoogleFonts.inter(
                  fontSize: Dimens.textMedium,
                  fontStyle: FontStyle.normal,
                  color: gray,
                  fontWeight: FontWeight.w500,
                ),
                style: GoogleFonts.lato(
                  fontSize: Dimens.textMedium,
                  fontStyle: FontStyle.normal,
                  color: white,
                  fontWeight: FontWeight.w400,
                ),
                trimCollapsedText: 'Read More',
                trimExpandedText: "Read Less",
                trimMode: TrimMode.Line,
                trimLines: 4,
              ),
            (feedList?.hastegs != null &&
                    ((feedList?.hastegs?.length ?? 0) > 0))
                ? Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    direction: Axis.horizontal,
                    children: List.generate(feedList?.hastegs?.length ?? 0, (
                      hashtagIndex,
                    ) {
                      return IntrinsicWidth(
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.fromLTRB(15, 6, 15, 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: transparent,
                            border: Border.all(width: 0.8, color: black),
                          ),
                          child: MyText(
                            color: white,
                            multilanguage: false,
                            text:
                                "# ${feedList?.hastegs?[hashtagIndex].name.toString() ?? ""}",
                            textalign: TextAlign.left,
                            fontsizeNormal: Dimens.textMedium,
                            maxline: 10,
                            fontwaight: FontWeight.w500,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                      );
                    }),
                  )
                : const SizedBox.shrink(),
            if ((savePostProvider.feedList?[index].feedContent?.length ?? 0) >
                0)
              Utils.postContent(
                index: index,
                typeData: "feed",
                description: feedList?.description ?? "",
                feedListData:
                    savePostProvider.feedList?[index].feedContent ?? [],
              ),
            Row(
              spacing: 10,
              crossAxisAlignment: .center,
              mainAxisAlignment: .spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: .start,
                    crossAxisAlignment: .center,
                    spacing: 14,
                    children: [
                      LikeWidget(
                        uiType: "feed",
                        contentType: "1",
                        apiType: "feed_api",
                        contentId: feedList?.id.toString() ?? "",
                        isUserLike: feedList?.isUserLike ?? 0,
                        totalLike: feedList?.totalLike ?? 0,
                      ),
                      Consumer<CommentProvider>(
                        builder: (context, commentProvider, child) {
                          return Utils.iconWithCount(
                            size: 25,
                            showText: true,
                            iconColor: white,
                            iconPath: Uil.comment_dots,
                            count: Utils.kmbGenerator(
                              feedList?.totalComment ?? 0,
                            ),
                            onTap: () {
                              final comProvider = Provider.of<CommentProvider>(
                                context,
                                listen: false,
                              );

                              comProvider.clearProvider();

                              Utils.commentSheet(
                                contentType: feedList?.isAd == 0 ? "1" : "2",
                                context: context,
                                videoid: feedList?.id.toString() ?? "",
                                index: index,
                                commentType: "feed",
                                shortVideoList: savePostProvider.feedList ?? [],
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () async {
                    if (Utils.checkLoginUser(context)) {
                      await bookmarkWidgetProvider.toggleBookmark(
                        contentId: feedList?.id.toString() ?? "",
                        type: savePostProvider.indexValue.toString(),
                        onBookmarkChanged: (isBookmarked) {
                          if (!isBookmarked) {
                            savePostProvider.removeFeedItem(feedList?.id ?? 0);
                          }
                        },
                      );
                    }
                  },
                  child: const Icon(Icons.bookmark, size: 20, color: white),
                ),
              ],
            ),
            MyText(
              color: gray,
              multilanguage: false,
              text:
                  "${Utils.dateConvert(feedList?.updatedAt.toString() ?? "", 'dd MMM, yyyy')} ${Utils.timeAgoCustom(DateTime.parse(feedList?.updatedAt.toString() ?? ""))}",
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textSmall,
              maxline: 1,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ],
        );
      },
    );
  }

  Widget shimmer() {
    return MediaQuery.removePadding(
      context: context,
      child: ResponsiveGridList(
        minItemWidth: 120,
        minItemsPerRow: 1,
        maxItemsPerRow: 1,
        horizontalGridSpacing: 0,
        verticalGridSpacing: 10,
        listViewBuilderOptions: ListViewBuilderOptions(
          scrollDirection: Axis.vertical,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
        ),
        children: List.generate(5, (index) {
          return Container(
            decoration: BoxDecoration(
              border: Border.all(
                width: 1,
                color: kIsWeb ? colorPrimaryDark : transparent,
              ),
            ),
            child: Column(
              mainAxisAlignment: .center,
              crossAxisAlignment: .start,
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(width: 1, color: gray),
                      ),
                      child: const CustomWidget.circular(
                        width: kIsWeb ? 50 : 35,
                        height: kIsWeb ? 50 : 35,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Row(
                        crossAxisAlignment: .start,
                        mainAxisAlignment: .center,
                        spacing: 2,
                        children: [
                          Flexible(
                            fit: FlexFit.loose,
                            child: CustomWidget.roundrectborder(
                              height: 10,
                              width: kIsWeb ? 250 : 150,
                            ),
                          ),
                          CustomWidget.roundrectborder(
                            height: 10,
                            width: kIsWeb ? 120 : 60,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const CustomWidget.circular(height: 30, width: 30),
                  ],
                ),
                CustomWidget.roundcorner(
                  height: 10,
                  width: MediaQuery.sizeOf(context).width,
                ),
                CustomWidget.roundcorner(
                  height: 10,
                  width: MediaQuery.sizeOf(context).width,
                ),
                CustomWidget.roundcorner(
                  height: 10,
                  width: MediaQuery.sizeOf(context).width,
                ),
                CustomWidget.roundcorner(
                  height: 10,
                  width: MediaQuery.sizeOf(context).width * 0.6,
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  children: List.generate(10, (index) {
                    return const CustomWidget.roundcorner(
                      width: kIsWeb ? 100 : 90,
                      height: kIsWeb ? 35 : 10,
                    );
                  }),
                ),
                kIsWeb
                    ? CustomWidget.roundcorner(
                        width: MediaQuery.of(context).size.width,
                        height: (MediaQuery.of(context).size.width > 1200)
                            ? 450
                            : 200,
                      )
                    : CustomWidget.roundcorner(
                        width: MediaQuery.sizeOf(context).width,
                        height: 200,
                      ),
                Row(
                  mainAxisAlignment: .spaceBetween,
                  crossAxisAlignment: .center,
                  children: [
                    CustomWidget.circular(height: 22, width: 22),
                    CustomWidget.roundcorner(height: 22, width: 22),
                    CustomWidget.circular(height: 22, width: 22),
                    CustomWidget.roundcorner(height: 22, width: 22),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  /* Ads Data */
  Widget buildAds() {
    if (savePostProvider.loading && !savePostProvider.loadMore) {
      return _adsShimmer();
    } else {
      if (savePostProvider.adsList != null &&
          (savePostProvider.adsList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          controller: _scrollController,
          child: adsWidget(),
        );
      } else {
        return NoData();
      }
    }
  }

  Widget adsWidget() {
    return ListView.separated(
      separatorBuilder: (context, index) {
        return SizedBox(height: 10);
      },
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      itemCount: savePostProvider.adsList?.length ?? 0,
      scrollDirection: Axis.vertical,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        final feedData = savePostProvider.adsList?[index];

        return Column(
          crossAxisAlignment: .start,
          mainAxisAlignment: .start,
          children: [
            /* Upload image show */
            Utils.adsContent(
              index: index,
              context: context,
              feedAdsList: savePostProvider.adsList ?? [],
            ),

            /* END */
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: .start,
                mainAxisAlignment: .start,
                children: [
                  /* Like other button */
                  Row(
                    mainAxisAlignment: .spaceBetween,
                    crossAxisAlignment: .center,
                    spacing: 14,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: .start,
                          crossAxisAlignment: .center,
                          spacing: 14,
                          children: [
                            /* Share Icon */
                            Utils.iconWithCount(
                              size: 25,
                              iconColor: white,
                              showText: false,
                              iconPath: Carbon.send_alt,
                              onTap: () {},
                            ),
                          ],
                        ),
                      ),
                      Utils.iconWithCount(
                        size: 20,
                        showText: false,
                        iconColor: white,
                        iconPath: Teenyicons.bookmark_solid,
                        count: Utils.kmbGenerator(20),
                        onTap: () async {
                          if (Utils.checkLoginUser(context)) {
                            await bookmarkWidgetProvider.toggleBookmark(
                              contentId: feedData?.id.toString() ?? "",
                              type: savePostProvider.indexValue.toString(),
                              onBookmarkChanged: (isBookmarked) {
                                if (!isBookmarked) {
                                  savePostProvider.removeAdsItem(
                                    feedData?.id ?? 0,
                                  );
                                }
                              },
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  /* END */
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /* ads shimmer */
  Widget _adsShimmer() {
    return ListView.separated(
      separatorBuilder: (context, index) {
        return SizedBox(height: 10);
      },
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      itemCount: 10,
      scrollDirection: Axis.vertical,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        return Column(
          crossAxisAlignment: .start,
          mainAxisAlignment: .start,
          children: [
            /* Upload image show */
            CustomWidget.rectangular(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.sizeOf(context).height * 0.35,
            ),

            /* END */
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: .start,
                mainAxisAlignment: .start,
                children: [
                  /* Like other button */
                  Row(
                    mainAxisAlignment: .spaceBetween,
                    crossAxisAlignment: .center,
                    spacing: 14,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: .start,
                          crossAxisAlignment: .center,
                          spacing: 14,
                          children: [
                            CustomWidget.roundcorner(width: 30, height: 30),
                            CustomWidget.roundcorner(width: 30, height: 30),

                            /* Share Icon */
                            CustomWidget.roundcorner(width: 30, height: 30),
                          ],
                        ),
                      ),
                      CustomWidget.roundcorner(width: 30, height: 30),
                    ],
                  ),
                  /* END */
                  /* Firends image show */
                  CustomWidget.roundcorner(width: 200, height: 10),
                  SizedBox(height: 10),
                  CustomWidget.rectangular(width: 400, height: 10),
                  CustomWidget.rectangular(width: 400, height: 10),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /* ===================== Challenge ===================== */
  Widget buildChallenge() {
    if (savePostProvider.loading && !savePostProvider.loadMore) {
      return _userShimer();
    } else {
      if (savePostProvider.shortList != null &&
          (savePostProvider.shortList?.length ?? 0) > 0) {
        return SingleChildScrollView(controller: _scrollController);
      } else {
        return NoData();
      }
    }
  }

  Widget challengeData() {
    return ListView.separated(
      itemBuilder: (context, index) {
        final dataList = savePostProvider.shortList?[index];
        return Column(
          crossAxisAlignment: .start,
          mainAxisAlignment: .start,

          children: [
            Row(
              crossAxisAlignment: .center,
              mainAxisAlignment: .start,
              spacing: 14,
              children: [
                MyNetworkImage(
                  imagePath: dataList?.userImage ?? "",
                  height: 40,
                  width: 40,
                  radius: 200,
                  fit: BoxFit.cover,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    mainAxisAlignment: .start,
                    spacing: 2,
                    children: [
                      MyText(
                        text: dataList?.userName ?? "",
                        color: white,
                        fontsizeNormal: Dimens.textTitle,
                        fontstyle: FontStyle.normal,
                        fontwaight: FontWeight.w600,
                      ),
                    ],
                  ),
                ),
                if (Constant.userID != dataList?.userId.toString())
                  FollowUnfollowButton(
                    channelType: false,
                    channelId: dataList?.userId.toString() ?? "",
                    dataList: dataList,
                    followers: 0,
                    isFollow: dataList?.isFollow ?? 0,
                    uiType: "short_ads",
                  ),
              ],
            ),
            SizedBox(height: 10),
            /* Video Player */
            SizedBox(
              height: 250,
              width: MediaQuery.sizeOf(context).width,
              child: VideoPlayerWidget(
                mainIndex: -1,
                pagePos: 0,
                imageUrl: "",
                videoUrl: dataList?.video.toString() ?? "",
              ),
            ),
            SizedBox(height: 10),
            /* Like Button */
            Row(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: .center,
                    mainAxisAlignment: .start,
                    spacing: 14,
                    children: [
                      LikeWidget(
                        uiType: "feed",
                        contentType: "4",
                        apiType: "short_api",
                        contentId: dataList?.id.toString() ?? "",
                        isUserLike: dataList?.isUserLike ?? 0,
                        totalLike: dataList?.totalLike ?? 0,
                      ),
                      Consumer<CommentProvider>(
                        builder: (context, commentProvider, child) {
                          return Utils.iconWithCount(
                            size: 25,
                            showText: true,
                            iconColor: white,
                            iconPath: Uil.comment_dots,
                            count: Utils.kmbGenerator(
                              dataList?.totalComment ?? 0,
                            ),
                            onTap: () {
                              commentProvider.clearProvider();

                              Utils.commentSheet(
                                contentType: "3",
                                context: context,
                                videoid: dataList?.id.toString() ?? "",
                                index: index,
                                commentType: "short_challenge",
                                shortVideoList: savePostProvider.shortList,
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Utils.iconWithCount(
                  size: 20,
                  showText: false,
                  iconColor: white,
                  iconPath: Teenyicons.bookmark_solid,
                  count: Utils.kmbGenerator(20),
                  onTap: () async {
                    if (Utils.checkLoginUser(context)) {
                      await bookmarkWidgetProvider.toggleBookmark(
                        contentId: dataList?.id.toString() ?? "",
                        type: savePostProvider.indexValue.toString(),
                        onBookmarkChanged: (isBookmarked) {
                          if (!isBookmarked) {
                            savePostProvider.removeShortItem(dataList?.id ?? 0);
                          }
                        },
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        );
      },
      separatorBuilder: (context, index) => SizedBox(height: 10),
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: savePostProvider.shortList?.length ?? 0,
    );
  }

  Widget _userShimer() {
    return ListView.separated(
      itemBuilder: (context, index) {
        return Column(
          crossAxisAlignment: .start,
          mainAxisAlignment: .start,

          children: [
            Row(
              crossAxisAlignment: .center,
              mainAxisAlignment: .start,
              spacing: 14,
              children: [
                CustomWidget.circular(height: 40, width: 40),
                Expanded(
                  child: CustomWidget.roundcorner(height: 10, width: 250),
                ),

                CustomWidget.roundcorner(height: 30, width: 80),
              ],
            ),
            SizedBox(height: 10),
            /* Video Player */
            CustomWidget.roundcorner(
              height: 250,
              width: MediaQuery.sizeOf(context).width,
            ),
            SizedBox(height: 10),
            /* Like Button */
            Row(
              mainAxisAlignment: .spaceBetween,
              crossAxisAlignment: .center,
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: .start,
                    crossAxisAlignment: .center,
                    children: [
                      const Iconify(
                        Carbon.favorite_filled,
                        color: gray,
                        size: 22,
                      ),
                      SizedBox(width: 4),
                      CustomWidget.roundcorner(
                        height: 10,
                        width: 24,
                      ), // static like count
                      SizedBox(width: 14),
                      const Iconify(Uil.comment_dots, color: gray, size: 22),
                      SizedBox(width: 4),
                      CustomWidget.roundcorner(
                        height: 10,
                        width: 24,
                      ), // static comment count
                      SizedBox(width: 14),
                      const Iconify(Carbon.send_alt, color: gray, size: 22),
                      SizedBox(width: 4),
                      CustomWidget.roundcorner(
                        height: 10,
                        width: 24,
                      ), // static share count
                      // static gift count
                    ],
                  ),
                ),
                CustomWidget.roundcorner(
                  height: 22,
                  width: 22,
                ), // bookmark shimmer
              ],
            ),
          ],
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: 10,
    );
  }
}
