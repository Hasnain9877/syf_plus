import 'dart:async';

import 'package:animations/animations.dart';

import '../../feed/feed_details.dart';
import '../../provider/playerprovider.dart';
import '../content_widget/bookmark_widget.dart';
import '../content_widget/follow_unfollow_button.dart';
import '../content_widget/like_widget.dart';
import '/model/chatmodel/conversionmodel.dart';
import '/model/shortmodel.dart';
import '/pages/bottombar.dart';
import '/pages/bottombarpages/profile.dart';
import '../short_pages.dart';
import '/provider/chatprovider.dart';
import '/provider/comment_provider.dart';
import '/provider/gift_provider.dart';
import '/provider/report_reason_provider.dart';
import '/provider/searchprovider.dart';
import '/utils/constant.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/nodata.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_wall_layout/flutter_wall_layout.dart';
import 'package:google_fonts/google_fonts.dart';
import '/utils/color.dart';
import 'package:iconify_flutter/icons/carbon.dart';
import 'package:iconify_flutter/icons/ri.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import '/pages/qrscanner.dart';
import '../../widget/mytext.dart';

class Search extends StatefulWidget {
  const Search({super.key});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  final searchController = TextEditingController();

  late SearchProvider searchProvider;
  final ScrollController _scrollController = ScrollController();
  final ScrollController _searchScrollController = ScrollController();
  final ScrollController _reelController = ScrollController();
  late ChatProvider chatProvider;
  late Future<List<ConversionModel>> _conversationFuture;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    searchProvider = Provider.of<SearchProvider>(context, listen: false);
    chatProvider = Provider.of<ChatProvider>(context, listen: false);
    _scrollController.addListener(_scrollListenerPlaylist);
    _searchScrollController.addListener(_searchScrollListenerPlaylist);
    _reelController.addListener(_scrollListenerReel);

    getApi();
    searchController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void getApi() {
    Future.wait([searchProvider.getHastag(), _fetchReelData(0)]);
  }

  /* Reel */
  void _scrollListenerReel() {
    if (!_reelController.hasClients) return;
    if (_reelController.offset >= _reelController.position.maxScrollExtent &&
        !_reelController.position.outOfRange &&
        (searchProvider.contentCurrentPage ?? 0) <
            (searchProvider.contentTotalPage ?? 0)) {
      printLog("My Current page is ${searchProvider.contentCurrentPage}");
      searchProvider.setContentLoadMore(true);
      _fetchReelData(searchProvider.contentCurrentPage ?? 0);
    }
  }

  Future<void> _fetchReelData(int? nextPage) async {
    if (searchProvider.shortVideoList != null &&
        searchProvider.shortVideoList!.isNotEmpty &&
        nextPage == 0) {
      return;
    }
    await searchProvider.getShortList((nextPage ?? 0) + 1);
  }

  /*  Pagination */
  void _scrollListenerPlaylist() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (searchProvider.currentPage ?? 0) < (searchProvider.totalPage ?? 0)) {
      searchProvider.setLoadMore(true);
      _fetchPlaylist(searchProvider.currentPage ?? 0);
    }
  }

  /* Reel Api */
  Future<void> _fetchPlaylist(int? nextPage) async {
    await searchProvider.getReelHastag((nextPage ?? 0) + 1);
  }

  /* Search Pagination */
  void _searchScrollListenerPlaylist() {
    if (!_searchScrollController.hasClients) return;
    if (_searchScrollController.offset >=
            _searchScrollController.position.maxScrollExtent &&
        !_searchScrollController.position.outOfRange &&
        (searchProvider.currentSearchPage ?? 0) <
            (searchProvider.totalSearchPage ?? 0)) {
      searchProvider.setSearchLoadMore(true);
      _fetchSearch(searchProvider.currentSearchPage ?? 0);
    }
  }

  /* Reel Api */
  Future<void> _fetchSearch(int? nextPage) async {
    await searchProvider.getSearchReelHastag(
      searchController.text.toString(),
      searchProvider.searchType ?? "",
      (nextPage ?? 0) + 1,
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    searchController.dispose();
    _reelController.dispose();
    _scrollController.dispose();
    _searchScrollController.dispose();
    _reelController.removeListener(_scrollListenerReel);
    _scrollController.removeListener(_scrollListenerPlaylist);
    _searchScrollController.removeListener(_searchScrollListenerPlaylist);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: AppBar(
        backgroundColor: appbgcolor,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0,
        surfaceTintColor: transparent,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: appbgcolor,
          systemNavigationBarColor: transparent,
        ),
        elevation: 10,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
          child: TextFormField(
            obscureText: false,
            keyboardType: TextInputType.text,
            autofocus: false,
            textInputAction: TextInputAction.next,
            controller: searchController,
            cursorColor: white,
            style: GoogleFonts.inter(
              fontSize: Dimens.textMedium,
              fontStyle: FontStyle.normal,
              color: white,
              letterSpacing: 1,
              fontWeight: FontWeight.w600,
            ),
            onChanged: (value) {
              if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();

              if (value.isEmpty) {
                searchProvider.searchClearData();
                searchProvider.setSearch("0");
                _fetchReelData(0);
              } else {
                _debounceTimer = Timer(
                  const Duration(milliseconds: 800),
                  () async {
                    searchProvider.searchClearData();
                    searchProvider.setSearch("1");
                    await _fetchSearch(0);
                  },
                );
              }
            },
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, size: 25, color: white),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              hintStyle: Utils.googleFontStyle(
                4,
                Dimens.textMedium,
                FontStyle.normal,
                white,
                FontWeight.w400,
              ),
              suffixIcon: searchController.text.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        searchProvider.searchClearData();
                        searchProvider.setSearch("0");
                        _fetchReelData(0);
                        searchController.clear();
                        FocusScope.of(context).unfocus();
                      },
                      child: const Icon(Icons.close, color: white, size: 22),
                    )
                  : IconButton(
                      icon: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: white,
                        size: 22,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const QrScanner()),
                        );
                      },
                    ),
              fillColor: blackFeed,
              filled: true,
              hintText: "Search",
            ),
          ),
        ),
        centerTitle: false,
      ),
      body: Consumer<SearchProvider>(
        builder: (context, searchProvider, child) {
          return RefreshIndicator(
            onRefresh: () async {
              getApi();
            },
            child: Column(
              crossAxisAlignment: .start,
              mainAxisAlignment: .start,
              children: [
                if (searchController.text.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: _hastageData(),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: _buildSearchTab(),
                  ),
                Expanded(
                  child: () {
                    // 1️⃣ Search has highest priority
                    if (searchController.text.isNotEmpty) {
                      return _buildSearchTabbar();
                    }

                    // 2️⃣ Hashtag selected
                    if (searchProvider.selectedHashtagId.isNotEmpty) {
                      return buildHoriData();
                    }

                    // 3️⃣ Default → Reel UI
                    return _buildReel();
                  }(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /* Hastag Started */
  Widget _hastageData() {
    if (searchProvider.loading) {
      return SingleChildScrollView(
        padding: EdgeInsets.zero,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          mainAxisAlignment: .spaceBetween,
          crossAxisAlignment: .center,
          spacing: 10,
          children: List.generate(10, (index) {
            return Container(
              padding: const EdgeInsets.all(10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: transparent,
              ),
              child: CustomWidget.roundcorner(height: 14, width: 100),
            );
          }),
        ),
      );
    } else {
      if (searchProvider.hasTagModel.status == 200 &&
          (searchProvider.hasTagModel.result?.length ?? 0) > 0) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: .start,
            spacing: 10,
            children: List.generate(
              searchProvider.hasTagModel.result?.length ?? 0,
              (index) {
                return InkWell(
                  onTap: () async {
                    final id =
                        searchProvider.hasTagModel.result?[index].id
                            .toString() ??
                        "";
                    final name =
                        searchProvider.hasTagModel.result?[index].name ?? "";

                    searchProvider.setIds(id, name);

                    if (searchProvider.selectedHashtagId.isNotEmpty) {
                      searchProvider.clearContent();
                      _fetchPlaylist(0);
                    } else {
                      _fetchReelData(0);
                    }
                  },
                  child: IntrinsicWidth(
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.fromLTRB(15, 6, 15, 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: black,
                        border: Border.all(width: 0.8, color: transparent),
                      ),
                      child: MyText(
                        color:
                            (searchProvider.selectedHashtagId ==
                                (searchProvider.hasTagModel.result?[index].id
                                        .toString() ??
                                    ""))
                            ? colorPrimary
                            : white,
                        multilanguage: false,
                        text:
                            "#${searchProvider.hasTagModel.result?[index].name ?? ""}",
                        textalign: TextAlign.left,
                        fontsizeNormal: Dimens.textMedium,
                        maxline: 10,
                        fontwaight: FontWeight.w500,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      } else {
        return SizedBox.shrink();
      }
    }
  }

  /* Dace life ui */
  Widget buildHoriData() {
    if (searchProvider.reelLoading && !searchProvider.loadMore) {
      return _shimmer();
    } else {
      if (searchProvider.reelHastagList != null &&
          (searchProvider.reelHastagList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              WallLayout(
                layersCount: 3,
                stonePadding: 2,
                physics: const NeverScrollableScrollPhysics(),
                stones: _generateInstagramPattern(
                  searchProvider.reelHastagList ?? [],
                  "hastag",
                ),
              ),
              if (searchProvider.loadMore)
                SizedBox(height: 50, child: Utils.pageLoader(context))
              else
                SizedBox.shrink(),
            ],
          ),
        );
      } else {
        return NoData();
      }
    }
  }

  /* Search Data */

  /* Search Tab */
  Widget _buildSearchTab() {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          color: blackFeed,
          height: 1,
          width: MediaQuery.of(context).size.width,
        ),
        Row(
          crossAxisAlignment: .start,
          mainAxisAlignment: .start,
          spacing: 10,
          children: [
            tabData(
              () {
                searchProvider.setSearchType("1");
                searchProvider.searchClearData();
                _fetchSearch(0);
              },
              "users",
              "1",
            ),
            tabData(
              () {
                searchProvider.setSearchType("2");
                searchProvider.searchClearData();
                _fetchSearch(0);
              },
              "reels",
              "2",
            ),
            tabData(
              () {
                searchProvider.setSearchType("3");
                searchProvider.searchClearData();
                _fetchSearch(0);
              },
              "feeds",
              "3",
            ),
          ],
        ),
      ],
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
          color: transparent,
          border: Border(
            bottom: BorderSide(
              color: searchProvider.searchType == count
                  ? colorPrimary
                  : transparent,
              style: BorderStyle.solid,
              width: 1,
            ),
          ),
          borderRadius: BorderRadius.circular(0),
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

  Widget _buildSearchTabbar() {
    if (searchProvider.searchloading && !searchProvider.searchLoadMore) {
      return (searchProvider.searchType == "1")
          ? _builUserShimmer()
          : (searchProvider.searchType == "2")
          ? videoShimmer()
          : shimmer();
    } else {
      if (searchProvider.searchList != null &&
          (searchProvider.searchList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          controller: _searchScrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              (searchProvider.searchType == "1")
                  ? _buildSearchUser()
                  : (searchProvider.searchType == "2")
                  ? buildSearchData()
                  : feedItem(),
              if (searchProvider.searchLoadMore)
                SizedBox(height: 50, child: Utils.pageLoader(context))
              else
                SizedBox.shrink(),
            ],
          ),
        );
      } else {
        return NoData();
      }
    }
  }

  Widget buildSearchData() {
    return ResponsiveGridList(
      minItemWidth: 120,
      minItemsPerRow: 3,
      maxItemsPerRow: 3,
      horizontalGridMargin: 0,
      horizontalGridSpacing: 2,
      verticalGridSpacing: 0,
      verticalGridMargin: 0,
      listViewBuilderOptions: ListViewBuilderOptions(
        scrollDirection: Axis.vertical,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
      ),
      children: List.generate(searchProvider.searchList?.length ?? 0, (index) {
        final shortList = searchProvider.searchList?[index];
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
                name: searchController.text.toString(),
                shortType: "search_short",
              ),
              "2",
            );
          },
          child: Stack(
            children: [
              MyNetworkImage(
                width: MediaQuery.of(context).size.width,
                height: 165,
                fit: BoxFit.cover,
                radius: 0,
                imagePath: (shortList?.isAd ?? 0) == 0
                    ? shortList?.portraitImg ?? ""
                    : shortList?.image ?? "",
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
                child: Consumer<PlayerProvider>(
                  builder: (context, viewProvider, child) {
                    final viewCount = viewProvider.getView(
                      shortList?.isAd == 0 ? "1" : "3",
                      shortList?.id.toString() ?? "",
                      shortList?.totalView ?? 0,
                    );
                    return Row(
                      crossAxisAlignment: .start,
                      mainAxisAlignment: .start,
                      spacing: 4,
                      children: [
                        const Icon(Icons.play_arrow, size: 20, color: white),
                        MyText(
                          color: white,
                          text: Utils.kmbGenerator(viewCount),
                          textalign: TextAlign.start,
                          fontsizeNormal: Dimens.textMedium,
                          multilanguage: false,
                          maxline: 2,
                          fontwaight: FontWeight.w500,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  /* Search USer List */
  Widget _buildSearchUser() {
    return MediaQuery.removePadding(
      context: context,
      child: ListView.separated(
        itemBuilder: (context, index) {
          final listData = searchProvider.searchList?[index];
          return ListTile(
            contentPadding: EdgeInsets.fromLTRB(14, 0, 14, 0),
            minVerticalPadding: 0,
            minTileHeight: 0,
            splashColor: transparent,
            hoverColor: transparent,
            onTap: () {
              int type = (listData?.role.toString() == "1") ? 0 : 1;
              if (Constant.userID == (listData?.id.toString() ?? "")) {
                Utils.navigatePage(
                  context,
                  Bottombar(bottomIndex: 4, userId: Constant.userID, isAd: "0"),
                  "",
                );
              } else {
                Utils.navigatePage(
                  context,
                  Profile(toUserId: listData?.id.toString() ?? "", isAd: type),
                  "2",
                );
              }
            },
            leading: kIsWeb
                ? MyNetworkImage(
                    imagePath: listData?.image ?? "",
                    height: 40,
                    width: 40,
                    radius: 200,
                    fit: BoxFit.cover,
                  )
                : Utils.gradientBorder(
                    height: 40,
                    width: 40,
                    radius: 200,
                    thickness: 1.5,
                    child: MyNetworkImage(
                      imagePath: listData?.image ?? "",
                      height: 40,
                      width: 40,
                      radius: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
            title: MyText(
              color: white,
              text: listData?.fullName ?? "",
              textalign: TextAlign.left,
              fontsizeNormal: Dimens.textMedium,
              multilanguage: false,
              maxline: 2,
              fontwaight: FontWeight.w400,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
            subtitle: MyText(
              color: white,
              text: listData?.userName ?? "",
              textalign: TextAlign.left,
              fontsizeNormal: Dimens.textMedium,
              multilanguage: false,
              maxline: 2,
              fontwaight: FontWeight.w400,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          );
        },
        separatorBuilder: (context, index) => SizedBox(height: 10),
        scrollDirection: Axis.vertical,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: searchProvider.searchList?.length ?? 0,
      ),
    );
  }

  /* Feed Content */
  Widget feedItem() {
    return ListView.separated(
      separatorBuilder: (context, index) =>
          index == (searchProvider.searchList?.length ?? 0) - 1
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: 8.0, bottom: 8),
              child: Utils.buildGradLine(),
            ),
      shrinkWrap: true,
      itemCount: searchProvider.searchList?.length ?? 0,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        final feedLi = searchProvider.searchList?[index];
        if (feedLi?.isAd == 0) {
          return OpenContainer(
            transitionType: ContainerTransitionType.fadeThrough,
            tappable: true,
            transitionDuration: Duration(milliseconds: 1000),
            closedColor: transparent,
            openColor: transparent,
            openBuilder: (context, action) =>
                FeedDetails(feedId: feedLi?.id.toString() ?? ""),
            closedBuilder: (context, action) => buildFeedContent(index),
          );
        } else {
          return _adsWidget(index);
        }
      },
    );
  }

  Widget buildFeedContent(int index) {
    final feedLi = searchProvider.searchList?[index];
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          crossAxisAlignment: .start,
          mainAxisAlignment: .start,
          children: [
            /* Profile data */
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: InkWell(
                hoverColor: transparent,
                splashColor: transparent,
                highlightColor: transparent,
                focusColor: transparent,
                onTap: () {
                  if (Constant.userID == (feedLi?.userId.toString() ?? "")) {
                    Utils.navigatePage(
                      context,
                      Bottombar(
                        bottomIndex: 4,
                        userId: Constant.userID,
                        isAd: "0",
                      ),
                      "2",
                    );
                  } else {
                    Utils.navigatePage(
                      context,
                      Profile(
                        toUserId: feedLi?.userId.toString() ?? "",
                        isAd: feedLi?.isAd ?? 0,
                      ),
                      "2",
                    );
                  }
                },
                child: Row(
                  crossAxisAlignment: .center,
                  mainAxisAlignment: .start,
                  spacing: 12,
                  children: [
                    kIsWeb
                        ? MyNetworkImage(
                            width: 35,
                            height: 35,
                            radius: 200,
                            fit: BoxFit.cover,
                            imagePath: feedLi?.profileImg.toString() ?? "",
                          )
                        : Utils.gradientBorder(
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: MyNetworkImage(
                                width: 35,
                                height: 35,
                                radius: 200,
                                fit: BoxFit.cover,
                                imagePath: feedLi?.profileImg.toString() ?? "",
                              ),
                            ),
                            width: 35,
                            height: 35,
                            radius: 200,
                          ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        spacing: 2,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                fit: FlexFit.loose,
                                child: MyText(
                                  color: white,
                                  multilanguage: false,
                                  text: (feedLi?.fullName == "")
                                      ? (feedLi?.userName.toString() ?? "")
                                      : (feedLi?.fullName.toString() ?? ""),
                                  textalign: TextAlign.left,
                                  fontsizeNormal: Dimens.textMedium,
                                  maxline: 1,
                                  fontwaight: FontWeight.w600,
                                  overflow: TextOverflow.ellipsis,
                                  fontstyle: FontStyle.normal,
                                ),
                              ),
                              SizedBox(width: 10),
                              if (feedLi?.isVerified == 1)
                                const Icon(
                                  Icons.verified,
                                  color: blue,
                                  size: 16,
                                ),
                            ],
                          ),
                          MyText(
                            color: gray,
                            multilanguage: false,
                            text: Utils.timeAgoCustom(
                              DateTime.parse(
                                feedLi?.createdAt.toString() ?? "",
                              ),
                            ),
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textSmall,
                            maxline: 1,
                            fontwaight: FontWeight.w500,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ],
                      ),
                    ),
                    if (Constant.userID != (feedLi?.userId.toString() ?? ""))
                      Row(
                        spacing: 10,
                        crossAxisAlignment: .center,
                        mainAxisAlignment: .end,
                        children: [
                          FollowUnfollowButton(
                            channelType: false,
                            channelId: feedLi?.userId.toString() ?? "",
                            dataList: feedLi,
                            followers: 0,
                            isFollow: feedLi?.isFollow ?? 0,
                            uiType: "feed",
                          ),

                          InkWell(
                            splashColor: transparent,
                            highlightColor: transparent,
                            hoverColor: transparent,
                            focusColor: transparent,
                            borderRadius: BorderRadius.circular(50),
                            onTap: () {
                              final re = Provider.of<ReportReasonProvider>(
                                context,
                                listen: false,
                              );

                              FocusManager.instance.primaryFocus?.unfocus();
                              re.clearProvider();

                              Utils.addReportDialog(
                                context: context,
                                contentType: "feed",
                                reelId: feedLi?.id.toString() ?? "",
                                reportUserId: feedLi?.userId.toString() ?? "",
                              );
                            },
                            child: Icon(
                              Icons.report_outlined,
                              color: white,
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            /* Upload image show */
            if ((searchProvider.searchList?[index].feedContent?.length ?? 0) >
                0)
              Utils.postContent(
                index: index,
                typeData: "search",
                description: feedLi?.description ?? "",
                feedListData:
                    searchProvider.searchList?[index].feedContent ?? [],
              ),

            /* END */
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: .start,
                mainAxisAlignment: .start,
                children: [
                  /* Like other button */ if ((feedLi?.feedContent?.length ??
                          0) >
                      0)
                    _buildLikeButton(index),
                  /* END */
                  /* Firends image show */
                  if ((feedLi?.feedContent?.length ?? 0) > 0)
                    Utils.friendsImage(
                      friendsImages: feedLi?.friends?.toString() ?? "",
                      friendsLike: feedLi?.friendsLike?.toString() ?? "",
                    ),
                  /* END */
                  /* Firends image show */
                  Utils.friendsImage(
                    friendsImages: feedLi?.friends?.toString() ?? "",
                    friendsLike: feedLi?.friendsLike?.toString() ?? "",
                  ),
                  SizedBox(height: 10),
                  (feedLi?.description != "")
                      ? ReadMoreText(
                          feedLi?.description.toString() ?? "",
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
                        )
                      : SizedBox.shrink(),
                  if (feedLi?.hastegs != null &&
                      ((feedLi?.hastegs?.length ?? 0) > 0))
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      direction: Axis.horizontal,
                      children: List.generate(feedLi?.hastegs?.length ?? 0, (
                        hashtagIndex,
                      ) {
                        return IntrinsicWidth(
                          child: MyText(
                            color: colorPrimary,
                            multilanguage: false,
                            text:
                                "# ${feedLi?.hastegs?[hashtagIndex].name.toString() ?? ""}",
                            textalign: TextAlign.left,
                            fontsizeNormal: Dimens.textMedium,
                            maxline: 10,
                            fontwaight: FontWeight.w500,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        );
                      }),
                    ),

                  /* Feed content not show description after call */
                  if ((feedLi?.feedContent ?? []).isEmpty) SizedBox(height: 10),
                  if ((feedLi?.feedContent ?? []).isEmpty)
                    _buildLikeButton(index),
                  if ((feedLi?.feedContent ?? []).isEmpty) SizedBox(height: 10),
                  /* END */
                  /* Firends image show */
                  if ((feedLi?.feedContent ?? []).isEmpty)
                    Utils.friendsImage(
                      friendsImages: feedLi?.friends?.toString() ?? "",
                      friendsLike: feedLi?.friendsLike?.toString() ?? "",
                    ),
                ],
              ),
            ),
          ],
        ),
        /* Gif View */
        Utils.showGift(index: index),
      ],
    );
  }

  Widget _buildLikeButton(int index) {
    final feedLi = searchProvider.searchList?[index];
    return Row(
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
              if (feedLi?.isLike == 1)
                LikeWidget(
                  uiType: "feed",
                  contentType: "1",
                  apiType: "feed_api",
                  contentId: feedLi?.id.toString() ?? "",
                  isUserLike: feedLi?.isUserLike ?? 0,
                  totalLike: feedLi?.totalLike ?? 0,
                ),
              if (feedLi?.isLike == 1)
                Consumer<CommentProvider>(
                  builder: (context, commentProvider, child) {
                    return Utils.iconWithCount(
                      size: 25,
                      showText: true,
                      iconColor: white,
                      iconPath: Uil.comment_dots,
                      count: Utils.kmbGenerator(feedLi?.totalComment ?? 0),
                      onTap: () {
                        final comProvider = Provider.of<CommentProvider>(
                          context,
                          listen: false,
                        );

                        comProvider.clearProvider();

                        Utils.commentSheet(
                          contentType: feedLi?.isAd == 0 ? "1" : "2",
                          context: context,
                          videoid: feedLi?.id.toString() ?? "",
                          index: index,
                          commentType: "feed",
                          shortVideoList: searchProvider.searchList ?? [],
                        );
                      },
                    );
                  },
                ),
              Consumer<ChatProvider>(
                builder: (context, chatProvider, chile) {
                  return Utils.iconWithCount(
                    size: 25,
                    iconColor: white,
                    showText: true,
                    count: Utils.kmbGenerator(feedLi?.totalShare ?? 0),
                    iconPath: Carbon.send_alt,
                    onTap: () {
                      if (Utils.checkLoginUser(context)) {
                        chatProvider.clearProviderShare();
                        _conversationFuture = chatProvider.getConversation(
                          Constant.firebaseId ?? "",
                        );
                        int safePageIndex =
                            ((feedLi?.feedContent?.isNotEmpty ?? false) &&
                                (searchProvider.pageIndex ?? 0) <
                                    (feedLi!.feedContent?.length ?? 0))
                            ? searchProvider.pageIndex ?? 0
                            : 0;

                        final dataList =
                            (feedLi?.feedContent?.isNotEmpty ?? false)
                            ? (feedLi?.feedContent?[safePageIndex])
                            : null;
                        final contentURL = ((feedLi?.feedContent ?? []).isEmpty)
                            ? feedLi?.description ?? ""
                            : (dataList?.contentType == 1)
                            ? (dataList?.image ?? "")
                            : (dataList?.video ?? "");

                        final meType = ((feedLi?.feedContent ?? []).isEmpty)
                            ? (TypeMessage.text)
                            : (dataList?.contentType == 1)
                            ? (TypeMessage.image)
                            : (TypeMessage.video);
                        final video = (dataList?.image ?? "");
                        printLog("Feed index  $index ");

                        Utils.showShareModelSheet(
                          context: context,
                          conversationFuture: _conversationFuture,
                          contentId: feedLi?.id.toString(),
                          contentType: "3",
                          url: contentURL,
                          messageType: meType,
                          videoThumb: video,
                          dataIndex: index,
                          contentList: searchProvider.searchList ?? [],
                          name: feedLi?.userName ?? "",
                        );
                      }
                    },
                  );
                },
              ),
              Utils.iconWithCount(
                size: 25,
                showText: false,
                iconColor: white,
                iconPath: Ri.gift_fill,
                count: Utils.kmbGenerator(20),
                onTap: () {
                  final giftProvider = Provider.of<GiftProvider>(
                    context,
                    listen: false,
                  );

                  Utils.moreBottomSheet(
                    context: context,
                    shortIndex: index,
                    contentId: feedLi?.id.toString() ?? "",
                    contentType: "3",
                    toUserId: feedLi?.userId.toString() ?? "",
                  );
                  giftProvider.clearProvider();

                  giftProvider.getProfile();
                  giftProvider.fetchGift(0);
                },
              ),
            ],
          ),
        ),
        BookmarkWidget(
          isUserLike: feedLi?.isBookmark ?? 0,
          contentId: feedLi?.id.toString() ?? "",
          screenType: "feed",
          type: "1",
        ),
      ],
    );
  }

  /* ======================================================= */
  Widget shimmer() {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: ResponsiveGridList(
        minItemWidth: 120,
        minItemsPerRow: 1,
        maxItemsPerRow: 1,
        horizontalGridSpacing: 0,
        verticalGridSpacing: 10,
        listViewBuilderOptions: ListViewBuilderOptions(
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
        ),
        children: List.generate(5, (index) {
          return Container(
            margin: EdgeInsets.fromLTRB(12, 0, 12, 0),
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

  /* Ads widget */

  Widget _adsWidget(int index) {
    final feedLi = searchProvider.searchList?[index];
    return Column(
      crossAxisAlignment: .start,
      mainAxisAlignment: .start,
      children: [
        /* Profile data */
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: InkWell(
            hoverColor: transparent,
            splashColor: transparent,
            highlightColor: transparent,
            focusColor: transparent,
            onTap: () {
              if (Constant.userID == (feedLi?.userId.toString() ?? "")) {
                Utils.navigatePage(
                  context,
                  Bottombar(bottomIndex: 4, userId: Constant.userID, isAd: "0"),
                  "",
                );
              } else {
                Utils.navigatePage(
                  context,
                  Profile(
                    toUserId: feedLi?.userId.toString() ?? "",
                    isAd: feedLi?.isAd ?? 0,
                  ),
                  "2",
                );
              }
            },
            child: Row(
              crossAxisAlignment: .center,
              mainAxisAlignment: .start,
              spacing: 12,
              children: [
                kIsWeb
                    ? MyNetworkImage(
                        width: 35,
                        height: 35,
                        radius: 200,
                        fit: BoxFit.cover,
                        imagePath: feedLi?.userImage ?? "",
                      )
                    : Utils.gradientBorder(
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: MyNetworkImage(
                            width: 35,
                            height: 35,
                            radius: 200,
                            fit: BoxFit.cover,
                            imagePath: feedLi?.userImage ?? "",
                          ),
                        ),
                        width: 35,
                        height: 35,
                        radius: 200,
                      ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    spacing: 2,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            fit: FlexFit.loose,
                            child: MyText(
                              color: white,
                              multilanguage: false,
                              text: feedLi?.userName ?? "",
                              textalign: TextAlign.left,
                              fontsizeNormal: Dimens.textMedium,
                              maxline: 1,
                              fontwaight: FontWeight.w600,
                              overflow: TextOverflow.ellipsis,
                              fontstyle: FontStyle.normal,
                            ),
                          ),
                          SizedBox(width: 10),
                          if (feedLi?.isVerified == 1)
                            const Icon(Icons.verified, color: blue, size: 16),
                        ],
                      ),
                      MyText(
                        color: gray,
                        multilanguage: false,
                        text: Utils.timeAgoCustom(
                          DateTime.parse(feedLi?.createdAt.toString() ?? ""),
                        ),
                        textalign: TextAlign.center,
                        fontsizeNormal: Dimens.textSmall,
                        maxline: 1,
                        fontwaight: FontWeight.w500,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ],
                  ),
                ),
                if (Constant.userID != (feedLi?.userId.toString() ?? ""))
                  FollowUnfollowButton(
                    channelType: false,
                    channelId: feedLi?.userId.toString() ?? "",
                    dataList: feedLi,
                    followers: 0,
                    isFollow: feedLi?.isFollow ?? 0,
                    uiType: "feed",
                  ),
              ],
            ),
          ),
        ),
        /* Upload image show */
        Utils.adsContent(
          index: index,
          context: context,
          feedAdsList: searchProvider.searchList ?? [],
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
                        LikeWidget(
                          uiType: "feed",
                          contentType: "2",
                          apiType: "feed_api",
                          contentId: feedLi?.id.toString() ?? "",
                          isUserLike: feedLi?.isUserLike ?? 0,
                          totalLike: feedLi?.totalLike ?? 0,
                        ),
                        Consumer<CommentProvider>(
                          builder: (context, commentProvider, child) {
                            return Utils.iconWithCount(
                              size: 25,
                              showText: true,
                              iconColor: white,
                              iconPath: Uil.comment_dots,
                              count: Utils.kmbGenerator(
                                feedLi?.totalComment ?? 0,
                              ),
                              onTap: () {
                                final comProvider =
                                    Provider.of<CommentProvider>(
                                      context,
                                      listen: false,
                                    );

                                comProvider.clearProvider();

                                Utils.commentSheet(
                                  contentType: feedLi?.isAd == 0 ? "1" : "2",
                                  context: context,
                                  videoid: feedLi?.id.toString() ?? "",
                                  index: index,
                                  commentType: "feed",
                                  shortVideoList:
                                      searchProvider.searchList ?? [],
                                );
                              },
                            );
                          },
                        ),
                        /* Share Icon */
                        Consumer<ChatProvider>(
                          builder: (context, chatProvider, chile) {
                            return Utils.iconWithCount(
                              size: 25,
                              iconColor: white,
                              showText: true,
                              count: Utils.kmbGenerator(
                                feedLi?.totalShare ?? 0,
                              ),
                              iconPath: Carbon.send_alt,
                              onTap: () {
                                if (Utils.checkLoginUser(context)) {
                                  chatProvider.clearProviderShare();
                                  _conversationFuture = chatProvider
                                      .getConversation(
                                        Constant.firebaseId ?? "",
                                      );
                                  final contentURL = feedLi?.contentType == 1
                                      ? (feedLi?.image ?? "")
                                      : (feedLi?.video ?? "");

                                  final meType = feedLi?.contentType == 1
                                      ? (TypeMessage.image)
                                      : (TypeMessage.video);

                                  printLog("Feed index  $index ");
                                  printLog(
                                    "My Image and video data. conentIndsc $index   ${feedLi?.contentType}",
                                  );

                                  Utils.showShareModelSheet(
                                    context: context,
                                    conversationFuture: _conversationFuture,
                                    contentId: feedLi?.id.toString(),
                                    contentType: "4",
                                    url: contentURL,
                                    messageType: meType,
                                    videoThumb: (feedLi?.image ?? ""),
                                    dataIndex: index,
                                    contentList:
                                        searchProvider.searchList ?? [],
                                    name: feedLi?.userName ?? "",
                                  );
                                }
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  BookmarkWidget(
                    isUserLike: feedLi?.isBookmark ?? 0,
                    contentId: feedLi?.id.toString() ?? "",
                    screenType: "feed",
                    type: "3",
                  ),
                ],
              ),
              /* END */
              /* Firends image show */
              Utils.friendsImage(
                friendsImages: feedLi?.friends?.toString() ?? "",
                friendsLike: feedLi?.friendsLike?.toString() ?? "",
              ),
              SizedBox(height: 10),
              MyText(
                color: white,
                multilanguage: false,
                text: feedLi?.title.toString() ?? "",
                textalign: TextAlign.left,
                fontsizeNormal: Dimens.textMedium,
                maxline: 10,
                fontwaight: FontWeight.w500,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /* Shimmer  */
  Widget _builUserShimmer() {
    return MediaQuery.removePadding(
      context: context,
      child: ListView.separated(
        itemBuilder: (context, index) {
          return ListTile(
            contentPadding: EdgeInsets.fromLTRB(14, 0, 14, 0),
            minVerticalPadding: 0,
            minTileHeight: 0,
            leading: kIsWeb
                ? CustomWidget.circular(height: 40, width: 40)
                : Utils.gradientBorder(
                    height: 40,
                    width: 40,
                    radius: 200,
                    thickness: 1.5,
                    child: CustomWidget.circular(height: 40, width: 40),
                  ),
            title: CustomWidget.roundcorner(height: 10, width: 200),
            subtitle: CustomWidget.roundcorner(height: 10, width: 150),
          );
        },
        separatorBuilder: (context, index) => SizedBox(height: 10),
        scrollDirection: Axis.vertical,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 10,
      ),
    );
  }

  Widget videoShimmer() {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: ResponsiveGridList(
        minItemWidth: 120,
        minItemsPerRow: 3,
        maxItemsPerRow: 3,
        horizontalGridMargin: 0,
        horizontalGridSpacing: 0,
        verticalGridSpacing: 0,
        verticalGridMargin: 0,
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

  /* Reel Data */

  Widget _buildReel() {
    if (searchProvider.contentLoading && !searchProvider.contentLoadMore) {
      return _shimmer();
    } else {
      if (searchProvider.shortVideoList != null &&
          (searchProvider.shortVideoList?.length ?? 0) > 0) {
        printLog(
          "My Total list lenght ${searchProvider.shortVideoList?.length ?? 0}",
        );
        printLog("My Total list lenght ${searchProvider.reelModel.morePage}");
        return SingleChildScrollView(
          controller: _reelController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              WallLayout(
                layersCount: 3,
                stonePadding: 2,
                physics: const NeverScrollableScrollPhysics(),
                stones: _generateInstagramPattern(
                  searchProvider.shortVideoList ?? [],
                  "search",
                ),
              ),
              if (searchProvider.contentLoadMore)
                Column(
                  children: [
                    SizedBox(height: 20),
                    SizedBox(height: 50, child: Utils.pageLoader(context)),
                  ],
                )
              else
                SizedBox.shrink(),
            ],
          ),
        );
      } else {
        return NoData();
      }
    }
  }

  List<Stone> _generateInstagramPattern(List<Result>? contentList, type) {
    List<Stone> stones = [];

    // Instagram pattern block of 6 stones
    List<Map<String, int>> pattern = [
      {"w": 1, "h": 1},
      {"w": 1, "h": 1},
      {"w": 1, "h": 2},
      /* r */
      {"w": 1, "h": 1},
      {"w": 1, "h": 1},
      {"w": 1, "h": 1},
    ];

    for (int i = 0; i < (contentList?.length ?? 0); i++) {
      final item = contentList?[i];
      final shape = pattern[i % pattern.length];
      stones.add(
        Stone(
          id: i,
          width: shape["w"] ?? 0,
          height: shape["h"] ?? 0,
          child: InkWell(
            splashColor: transparent,
            focusColor: transparent,
            highlightColor: transparent,
            hoverColor: transparent,
            onTap: () {
              printLog(
                "My search reel id is ${contentList?[i].id.toString() ?? ""}",
              );
              if ((contentList?[i].id.toString() ?? "").isNotEmpty) {
                Utils.navigatePage(
                  context,
                  ShortPages(
                    initialIndex: i,
                    hastagId: searchProvider.selectedHashtagId,
                    shortType: type ?? "",
                    reelTabIndex: "1",
                    name: searchController.text.toString(),
                    reelId: item?.id.toString(),
                  ),
                  "2",
                );
              }
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(0),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MyNetworkImage(
                    height: 150,
                    width: 150,
                    radius: 0,
                    imagePath: ((item?.isAd ?? 0) == 1)
                        ? item?.image
                        : item?.portraitImg,
                    fit: BoxFit.cover,
                  ),
                  if ((item?.contentType ?? 0) == 2)
                    const Icon(
                      Icons.play_arrow_outlined,
                      size: 20,
                      color: white,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return stones;
  }

  Widget _shimmer() {
    return WallLayout(
      layersCount: 3, // 3 layers for explore pattern grid
      stonePadding: 0,
      physics: const AlwaysScrollableScrollPhysics(),
      stones: _generateInstagramPatternShimmer(),
    );
  }

  List<Stone> _generateInstagramPatternShimmer() {
    List<Stone> stones = [];

    // Instagram pattern block of 6 stones
    List<Map<String, int>> pattern = [
      {"w": 1, "h": 1},
      {"w": 1, "h": 1},
      {"w": 1, "h": 2},
      /* r */
      {"w": 1, "h": 1},
      {"w": 1, "h": 1},
      {"w": 1, "h": 1},
    ];

    for (int i = 0; i < 50; i++) {
      final shape = pattern[i % pattern.length];

      stones.add(
        Stone(
          id: i,
          width: shape["w"] ?? 0,
          height: shape["h"] ?? 0,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(0),
            child: Stack(
              fit: StackFit.expand,
              children: [CustomWidget.rectangular(height: 150, width: 150)],
            ),
          ),
        ),
      );
    }

    return stones;
  }
}
