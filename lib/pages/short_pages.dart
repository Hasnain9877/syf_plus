import 'dart:async';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:preload_page_view/preload_page_view.dart';
import 'package:syfplus/reels/uploadshort.dart';
import '../provider/profileprovider.dart';
import '../utils/adhelper.dart';
import '../utils/constant.dart';
import '../webservice/apiservice.dart';
import '/pages/content_widget/other_widget.dart';
import '/pages/reelsplayer.dart';
import '/provider/gift_provider.dart';
import '/provider/location_provider.dart';
import '/provider/shortpageprovider.dart';
import '/utils/color.dart';
import '/utils/customwidget.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/nopost.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class _FeedEntry {
  final bool isAd;
  final int reelIndex;
  final NativeAd? ad;
  _FeedEntry.reel(this.reelIndex) : isAd = false, ad = null;
  _FeedEntry.ad(this.ad) : isAd = true, reelIndex = -1;
}

class ShortPages extends StatefulWidget {
  final String? shortType, userId, hastagId, name, reelId, reelTabIndex;
  final int? initialIndex;
  const ShortPages({
    super.key,
    this.reelTabIndex,
    this.name,
    this.reelId,
    this.shortType,
    this.hastagId,
    required this.initialIndex,
    this.userId,
  });

  @override
  State<ShortPages> createState() => _ShortPagesState();
}

class _ShortPagesState extends State<ShortPages> {
  late ShortPageProvider shortPageProvider;
  late LocationProvider locationProvider;

  final commentController = TextEditingController();
  PreloadPageController? pageController;

  int _currentPageIndex = 0;
  String _currentReelUserId = "";

  late ProfileProvider profileProvider;

  @override
  void initState() {
    super.initState();
    shortPageProvider = Provider.of<ShortPageProvider>(context, listen: false);
    profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    locationProvider = Provider.of<LocationProvider>(context, listen: false);
    pageController = PreloadPageController(
      initialPage: widget.initialIndex ?? 0,
    );
    if (widget.shortType == "following" || widget.shortType == "search") {
      _fetchInstaSearch();
    } else {
      _fetchDataAndInitialize();
    }
    AdHelper.preloadNativeAds();
  }

  Map<String, dynamic>? get _currentReelData {
    final list = shortPageProvider.commonShortList;
    if (list == null || _currentPageIndex >= list.length) return null;
    final item = list[_currentPageIndex];
    if (item.isAd == 1) return null;
    return item.toJson();
  }

  Future<void> _fetchDataAndInitialize() async {
    final pageSize = 10;
    final targetIndex = widget.initialIndex ?? 0;
    final targetPage = (targetIndex ~/ pageSize) + 1;

    // ✅ Sequential load pages before navigating
    for (var p = 1; p <= targetPage; p++) {
      if (widget.shortType == "search_short") {
        await shortPageProvider.getSearchReelAPi(p, widget.name ?? "");
      } else {
        await shortPageProvider.getCommonApi(
          widget.shortType ?? "",
          widget.userId ?? "",
          widget.hastagId ?? "",
          p,
          widget.name ?? "",
          reelId: widget.reelId ?? "",
        );
      }
    }

    // ✅ Jump only after all data ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (pageController?.hasClients ?? false) {
        pageController!.jumpToPage(targetIndex);
        Future.delayed(const Duration(milliseconds: 200), () {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final firstItem = shortPageProvider.commonShortList?.first;
            if (firstItem != null) {
              setState(() {
                _currentReelUserId = firstItem.userId.toString();
              });
            }
          });

          int? totalLoaded;
          int? totalPage;
          int? currentPage;
          if (widget.shortType == "search_short") {
            totalLoaded = shortPageProvider.searchList?.length ?? 0;
          } else {
            totalLoaded = shortPageProvider.commonShortList?.length ?? 0;
          }
          totalPage = shortPageProvider.totalPage ?? 0;
          currentPage = shortPageProvider.currentPage ?? 1;

          if (totalLoaded - targetIndex <= 2 &&
              currentPage < totalPage &&
              !(shortPageProvider.loading)) {
            // load next page early
            _fetchCommonApiData();
          }
        });
      }
    });
  }

  Future<void> _fetchCommonApiData() async {
    int nextPage = (shortPageProvider.currentPage ?? 0) + 1;

    if ((shortPageProvider.morePage ?? false) &&
        !shortPageProvider.loading &&
        nextPage <= (shortPageProvider.totalPage ?? 0)) {
      if (widget.shortType == "search_short") {
        await shortPageProvider.getSearchReelAPi(nextPage, widget.name ?? "");
      } else {
        await shortPageProvider.getCommonApi(
          widget.shortType ?? "",
          widget.userId ?? "",
          widget.hastagId ?? "",
          nextPage,
          widget.name ?? "",
          reelId: widget.reelId ?? "",
        );
      }
    }
  }

  /* Type is inst type this fincation call */
  /* New Data */
  Future<void> _fetchInstaSearch() async {
    // Load first page ONLY
    await shortPageProvider.getReelById(
      widget.reelTabIndex.toString(),
      1,
      reelId: widget.reelId.toString(),
      latitude: locationProvider.latitude.toString(),
      longitude: locationProvider.longitude.toString(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final firstItem = shortPageProvider.commonShortList?.first;
      if (firstItem != null) {
        setState(() {
          _currentReelUserId = firstItem.userId.toString();
        });
      }
    });
  }

  Future<void> _fetchCommonApiReel() async {
    final nextPage = (shortPageProvider.currentPage ?? 0) + 1;

    if ((shortPageProvider.currentPage ?? 0) <=
            (shortPageProvider.totalPage ?? 0) &&
        nextPage <= (shortPageProvider.totalPage ?? 0)) {
      await shortPageProvider.getReelById(
        widget.reelTabIndex.toString(),
        nextPage,
        reelId: widget.reelId,
        latitude: locationProvider.latitude.toString(),
        longitude: locationProvider.longitude.toString(),
      );
    }
  }

  final Map<int, NativeAd?> _resolvedAdSlots =
      {}; // slot# -> ad, or null = permanently skipped
  int _currentFeedIndex = 0;
  static const int _lockAheadBuffer = 2;

  List<_FeedEntry> _buildAdFeed(int itemCount) {
    final entries = <_FeedEntry>[];
    int adSlot = 0;
    for (int i = 0; i < itemCount; i++) {
      entries.add(_FeedEntry.reel(i));
      final isSlotBoundary = (i + 1) % 5 == 0 && i != itemCount - 1;
      if (isSlotBoundary) {
        final positionIfInserted = entries.length;
        if (_resolvedAdSlots.containsKey(adSlot)) {
          final ad = _resolvedAdSlots[adSlot];
          if (ad != null) entries.add(_FeedEntry.ad(ad));
        } else {
          final ad = AdHelper.takeReadyNativeAd();
          if (ad != null) {
            _resolvedAdSlots[adSlot] = ad;
            entries.add(_FeedEntry.ad(ad));
          } else if (positionIfInserted <=
              _currentFeedIndex + _lockAheadBuffer) {
            _resolvedAdSlots[adSlot] = null; // give up on this slot for good
          }
        }
        adSlot++;
      }
    }
    return entries;
  }

  int _feedIndexForReelIndex(int reelIndex, List<_FeedEntry> feed) {
    for (int f = 0; f < feed.length; f++) {
      if (!feed[f].isAd && feed[f].reelIndex == reelIndex) return f;
    }
    return reelIndex; // fallback
  }

  @override
  void dispose() {
    pageController?.dispose();
    shortPageProvider.clearProvider();
    for (final ad in _resolvedAdSlots.values) {
      ad?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      body: Consumer<ShortPageProvider>(
        builder: (context, shortPageProvider, child) {
          return RefreshIndicator(
            onRefresh: () async {
              _fetchDataAndInitialize();
              _fetchInstaSearch();
            },
            child: Stack(
              children: [
                widget.shortType == "search_short"
                    ? _buildSearchShort()
                    : (widget.shortType == "following" ||
                          widget.shortType == "search")
                    ? _buildReelCommonShort()
                    : _buildCommonShort(),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(
                              Icons.arrow_back,
                              size: 30,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          if (_currentReelUserId == Constant.userID &&
                              _currentReelData != null) ...[
                            // Edit button
                            InkWell(
                              onTap: () {
                                final reelData = _currentReelData!;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => UploadShort(
                                      reelData: reelData,
                                      isEdit: true,
                                    ),
                                  ),
                                ).then((_) {
                                  _fetchDataAndInitialize();
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Delete button
                            InkWell(
                              onTap: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: const Color(0xFF1C1C1E),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    title: Text(
                                      "Delete Reel",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    content: Text(
                                      "Are you sure you want to delete this reel?",
                                      style: const TextStyle(
                                        color: Colors.white70,
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: Text(
                                          "Cancel",
                                          style: const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.red,
                                        ),
                                        child: Text(
                                          "Delete",
                                          style: const TextStyle(
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  final result = await ApiService().deleteReel(
                                    _currentReelData!['id'].toString(),
                                  );
                                  if (result.status == 200) {
                                    profileProvider.getReel(
                                      Constant.userID ?? "0",
                                      1,
                                    );
                                    shortPageProvider.commonShortList?.removeAt(
                                      _currentPageIndex,
                                    );
                                    if (shortPageProvider
                                        .commonShortList!
                                        .isEmpty) {
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }
                                    } else {
                                      setState(() {});
                                      if (_currentPageIndex >=
                                          (shortPageProvider
                                                  .commonShortList
                                                  ?.length ??
                                              0)) {
                                        _currentPageIndex =
                                            (shortPageProvider
                                                    .commonShortList
                                                    ?.length ??
                                                0) -
                                            1;
                                      }
                                      final newFeed = _buildAdFeed(
                                        shortPageProvider
                                                .commonShortList
                                                ?.length ??
                                            0,
                                      );
                                      final jumpTarget = _feedIndexForReelIndex(
                                        _currentPageIndex,
                                        newFeed,
                                      );
                                      pageController?.jumpToPage(jumpTarget);
                                    }
                                    if (context.mounted) {
                                      Utils.displaySuccessMotionToast(
                                        context,
                                        "success",
                                        "Reel deleted",
                                        false,
                                      );
                                    }
                                  } else {
                                    if (context.mounted) {
                                      Utils.displaySuccessMotionToast(
                                        context,
                                        "error",
                                        result.message ?? "Delete failed",
                                        false,
                                      );
                                    }
                                  }
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /* Common Widget */
  Widget _buildCommonShort() {
    if (shortPageProvider.loading) {
      return shimmer();
    } else {
      if (shortPageProvider.commonShortList != null &&
          (shortPageProvider.commonShortList?.length ?? 0) > 0) {
        return _buildCommonWidget();
      } else {
        return const NoPost();
      }
    }
  }

  Widget _buildCommonWidget() {
    final reelList = shortPageProvider.commonShortList ?? [];
    final feed = _buildAdFeed(reelList.length);

    return PreloadPageView.builder(
      itemCount: feed.length,
      scrollDirection: Axis.vertical,
      preloadPagesCount: 1,
      controller: pageController,
      onPageChanged: (feedIndex) async {
        _currentFeedIndex = feedIndex;
        AdHelper.preloadNativeAds();

        final entry = feed[feedIndex];
        if (entry.isAd) {
          // still let a rebuild happen so upcoming slots keep resolving
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted) setState(() {});
          });
          return;
        }

        final index = entry.reelIndex;
        if (mounted) {
          setState(() {
            _currentPageIndex = index;
            final item = shortPageProvider.commonShortList?[index];
            _currentReelUserId = item?.userId.toString() ?? "";
          });
        }

        final gi = Provider.of<GiftProvider>(context, listen: false);
        final shortList = shortPageProvider.commonShortList?[index];
        bool isVideoPremium = shortList?.isPublish == 1;

        if (!isVideoPremium) {
          if (feedIndex > 0) {
            pageController?.jumpToPage(feedIndex - 1);
          } else {
            pageController?.jumpToPage(0);
          }
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
          return;
        }

        if ((index + 1) == (shortPageProvider.commonShortList?.length ?? 0) &&
            shortPageProvider.morePage == true &&
            shortPageProvider.loading == false) {
          _fetchCommonApiData();
        }

        gi.clearGift();

        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) setState(() {}); // resolve next ad slot(s) as pool fills
        });
      },
      itemBuilder: (context, feedIndex) {
        final entry = feed[feedIndex];
        if (entry.isAd) {
          return Container(
            color: Colors.black,
            child: Center(child: Utils.showPreloadedNativeAd(entry.ad)),
          );
        }

        final index = entry.reelIndex;
        final shortList = shortPageProvider.commonShortList?[index];
        final image = shortList?.isAd == 0
            ? (shortList?.portraitImg.toString() ?? "")
            : (shortList?.image.toString() ?? "");
        final video = shortList?.isAd == 0
            ? (shortList?.content.toString() ?? "")
            : (shortList?.video.toString() ?? "");
        final bookmarkWidget = widget.shortType == "bookmark_short";

        if (shortList?.isAd == 0) {
          return Stack(
            alignment: Alignment.center,
            children: [
              ReelsPlayer(
                contentId: shortList?.id.toString() ?? "",
                index: index,
                type: "1",
                totalViewReels: shortList?.totalView ?? 0,
                contenttype: "1",
                thumbnailImg: image,
                videoUrl: shortList?.streamUrl ?? video,
                hlsUrl: shortList?.hlsUrl,
                qualityUrls: shortList?.qualityUrls,
                contentWidget: OtherWidget(
                  searchItemType: "short",
                  isBookMark: bookmarkWidget,
                  searchList: [],
                  index: index,
                  shortVideoList: shortPageProvider.commonShortList,
                ),
              ),
              Utils.showGift(index: index),
            ],
          );
        } else {
          return _adsWidget(index);
        }
      },
    );
  }

  Widget _buildReelCommonShort() {
    if (shortPageProvider.loading) {
      return shimmer();
    } else {
      if (shortPageProvider.commonShortList != null &&
          (shortPageProvider.commonShortList?.length ?? 0) > 0) {
        return _buildReelCommonWidget();
      } else {
        return const NoPost();
      }
    }
  }

  Widget _buildReelCommonWidget() {
    final reelList = shortPageProvider.commonShortList ?? [];
    final feed = _buildAdFeed(reelList.length);

    return PageView.builder(
      itemCount: feed.length,
      scrollDirection: Axis.vertical,
      onPageChanged: (feedIndex) async {
        _currentFeedIndex = feedIndex;
        AdHelper.preloadNativeAds();

        final entry = feed[feedIndex];
        if (entry.isAd) {
          // rebuild shortly after so upcoming ad slots keep getting resolved
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted) setState(() {});
          });
          return;
        }

        final index = entry.reelIndex;
        if (mounted) {
          setState(() {
            _currentPageIndex = index;
            final item = shortPageProvider.commonShortList?[index];
            _currentReelUserId = item?.userId.toString() ?? "";
          });
        }

        final gi = Provider.of<GiftProvider>(context, listen: false);
        final shortList = shortPageProvider.commonShortList?[index];
        bool isVideoPremium = shortList?.isPublish == 1;

        if (!isVideoPremium) {
          if (feedIndex > 0) {
            pageController?.jumpToPage(feedIndex - 1);
          } else {
            pageController?.jumpToPage(0);
          }
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
          return;
        }

        if (shortPageProvider.morePage == true &&
            index >= (shortPageProvider.commonShortList!.length - 2)) {
          _fetchCommonApiReel();
        }

        gi.clearGift();

        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) setState(() {});
        });
      },
      itemBuilder: (context, feedIndex) {
        final entry = feed[feedIndex];
        if (entry.isAd) {
          return Container(
            color: Colors.black,
            child: Center(child: Utils.showPreloadedNativeAd(entry.ad)),
          );
        }

        final index = entry.reelIndex;
        final shortList = shortPageProvider.commonShortList?[index];

        if (shortList?.isAd == 0) {
          return Stack(
            alignment: Alignment.center,
            children: [
              /* Reels Video */
              ReelsPlayer(
                contentId: shortList?.id.toString() ?? "",
                index: index,
                totalViewReels: shortList?.totalView ?? 0,
                type: "1",
                contenttype: "1",
                thumbnailImg: shortList?.portraitImg.toString() ?? "",
                videoUrl: shortList?.content.toString() ?? "",
                contentWidget: OtherWidget(
                  searchItemType: "short",
                  isBookMark: false,
                  searchList: [],
                  index: index,
                  shortVideoList: shortPageProvider.commonShortList,
                ),
              ),
              /* Gif View */
              Utils.showGift(index: index),
            ],
          );
        } else {
          return _adsWidget(index);
        }
      },
    );
  }

  /* Search */
  Widget _buildSearchShort() {
    if (shortPageProvider.loading) {
      return shimmer();
    } else {
      if (shortPageProvider.searchList != null &&
          (shortPageProvider.searchList?.length ?? 0) > 0) {
        return _buildSearchWidget();
      } else {
        return const NoPost();
      }
    }
  }

  /* All short video Data */
  Widget _buildSearchWidget() {
    final searchItems = shortPageProvider.searchList ?? [];
    final feed = _buildAdFeed(searchItems.length);

    return PreloadPageView.builder(
      itemCount: feed.length,
      scrollDirection: Axis.vertical,
      controller: pageController,
      preloadPagesCount: 1,
      onPageChanged: (feedIndex) async {
        _currentFeedIndex = feedIndex;
        AdHelper.preloadNativeAds();

        final entry = feed[feedIndex];
        if (entry.isAd) {
          // rebuild shortly after so upcoming slots keep getting resolved
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted) setState(() {});
          });
          return;
        }

        final index = entry.reelIndex;
        if (mounted) {
          setState(() {
            _currentPageIndex = index;
            final item = shortPageProvider.searchList?[index];
            _currentReelUserId = item?.userId.toString() ?? "";
          });
        }

        final gi = Provider.of<GiftProvider>(context, listen: false);
        final shortList = shortPageProvider.searchList?[index];
        bool isVideoPremium = shortList?.isPublish == 1;

        if (!isVideoPremium) {
          if (feedIndex > 0) {
            pageController?.jumpToPage(feedIndex - 1);
          } else {
            pageController?.jumpToPage(0);
          }
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
          return;
        }

        if ((index + 1) == (shortPageProvider.searchList?.length ?? 0) &&
            shortPageProvider.morePage == true &&
            shortPageProvider.loading == false) {
          _fetchCommonApiData();
        }

        gi.clearGift();

        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) setState(() {});
        });
      },
      itemBuilder: (context, feedIndex) {
        final entry = feed[feedIndex];
        if (entry.isAd) {
          return Container(
            color: Colors.black,
            child: Center(child: Utils.showPreloadedNativeAd(entry.ad)),
          );
        }

        final index = entry.reelIndex;
        final shortList = shortPageProvider.searchList?[index];
        final image = shortList?.isAd == 0
            ? (shortList?.portraitImg.toString() ?? "")
            : (shortList?.image.toString() ?? "");
        final video = shortList?.isAd == 0
            ? (shortList?.content.toString() ?? "")
            : (shortList?.video.toString() ?? "");

        if (shortList?.isAd == 0) {
          return Stack(
            alignment: Alignment.center,
            children: [
              /* Reels Video */
              ReelsPlayer(
                contentId: shortList?.id.toString() ?? "",
                index: index,
                type: "1",
                totalViewReels: shortList?.totalView ?? 0,
                contenttype: "1",
                thumbnailImg: image,
                videoUrl: shortList?.streamUrl ?? video,
                hlsUrl: shortList?.hlsUrl,
                qualityUrls: shortList?.qualityUrls,
                contentWidget: OtherWidget(
                  searchItemType: "search_reel",
                  isBookMark: false,
                  searchList: shortPageProvider.searchList ?? [],
                  index: index,
                  shortVideoList: [],
                ),
              ),
              /* Gif View */
              Utils.showGift(index: index),
            ],
          );
        } else {
          return _adsWidgetSearch(index);
        }
      },
    );
  }

  Widget _adsWidget(int index) {
    return Stack(
      children: [
        MyNetworkImage(
          height: MediaQuery.sizeOf(context).height,
          width: MediaQuery.sizeOf(context).width,
          fit: BoxFit.fill,
          radius: 0,
          imagePath: shortPageProvider.commonShortList?[index].image ?? "",
        ),
        if ((shortPageProvider.commonShortList?[index].contentType ?? "") == 1)
          Positioned(
            bottom: 10,
            left: 10,
            right: 10,
            child: OtherWidget(
              searchItemType: "short",
              isBookMark: false,
              searchList: [],
              shortVideoList: shortPageProvider.commonShortList,
              index: index,
            ),
          ),
        if ((shortPageProvider.commonShortList?[index].contentType ?? "") == 2)
          ReelsPlayer(
            contentId:
                shortPageProvider.commonShortList?[index].id.toString() ?? "",
            totalViewReels:
                shortPageProvider.commonShortList?[index].totalView ?? 0,
            index: index,
            type: "2",
            contenttype: "3",
            videoUrl: shortPageProvider.commonShortList?[index].video ?? "",
            thumbnailImg: shortPageProvider.commonShortList?[index].image ?? "",
            contentWidget: OtherWidget(
              searchItemType: "short",
              isBookMark: false,
              searchList: [],
              shortVideoList: shortPageProvider.commonShortList,
              index: index,
            ),
          ),
      ],
    );
  }

  Widget _adsWidgetSearch(int index) {
    return Stack(
      children: [
        MyNetworkImage(
          height: MediaQuery.sizeOf(context).height,
          width: MediaQuery.sizeOf(context).width,
          fit: BoxFit.fill,
          radius: 0,
          imagePath: shortPageProvider.searchList?[index].image ?? "",
        ),
        if ((shortPageProvider.searchList?[index].contentType ?? "") == 1)
          Positioned(
            bottom: 10,
            left: 10,
            right: 10,
            child: OtherWidget(
              searchItemType: "search_reel",
              isBookMark: false,
              searchList: shortPageProvider.searchList ?? [],
              shortVideoList: [],
              index: index,
            ),
          ),
        if ((shortPageProvider.searchList?[index].contentType ?? "") == 2)
          ReelsPlayer(
            contentId: shortPageProvider.searchList?[index].id.toString() ?? "",
            type: "2",
            index: index,
            totalViewReels: shortPageProvider.searchList?[index].totalView ?? 0,
            contenttype: "3",
            videoUrl: shortPageProvider.searchList?[index].video ?? "",
            thumbnailImg: shortPageProvider.searchList?[index].image ?? "",
            contentWidget: OtherWidget(
              isBookMark: false,
              searchItemType: "search_reel",
              searchList: shortPageProvider.searchList ?? [],
              shortVideoList: [],
              index: index,
            ),
          ),
      ],
    );
  }

  /* Shimmer */
  Widget shimmer() {
    return Stack(
      children: [
        PageView.builder(
          itemCount: 1,
          scrollDirection: Axis.vertical,
          allowImplicitScrolling: true,
          itemBuilder: (context, index) {
            return Stack(
              children: [
                Container(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height,
                  color: appbgcolor,
                ),
                const Positioned.fill(
                  bottom: 30,
                  right: 20,
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: Column(
                      mainAxisAlignment: .end,
                      crossAxisAlignment: .center,
                      children: [
                        CustomWidget.circular(width: 25, height: 25),
                        SizedBox(height: 10),
                        CustomWidget.roundrectborder(width: 30, height: 15),
                        SizedBox(height: 20),
                        CustomWidget.circular(width: 25, height: 25),
                        SizedBox(height: 10),
                        CustomWidget.roundrectborder(width: 30, height: 15),
                        SizedBox(height: 20),
                        CustomWidget.circular(width: 25, height: 25),
                        SizedBox(height: 10),
                        CustomWidget.roundrectborder(width: 30, height: 15),
                        SizedBox(height: 20),
                        CustomWidget.circular(width: 25, height: 25),
                        SizedBox(height: 10),
                        CustomWidget.roundrectborder(width: 30, height: 15),
                        SizedBox(height: 20),
                        CustomWidget.circular(width: 25, height: 25),
                        SizedBox(height: 20),
                        CustomWidget.roundrectborder(width: 45, height: 45),
                      ],
                    ),
                  ),
                ),
                const Positioned.fill(
                  bottom: 30,
                  left: 20,
                  right: 20,
                  child: Column(
                    mainAxisAlignment: .end,
                    crossAxisAlignment: .start,
                    children: [
                      Row(
                        children: [
                          CustomWidget.roundcorner(width: 30, height: 30),
                          SizedBox(width: 10),
                          CustomWidget.roundrectborder(width: 150, height: 15),
                        ],
                      ),
                      SizedBox(height: 10),
                      CustomWidget.roundrectborder(width: 200, height: 15),
                      CustomWidget.roundrectborder(width: 200, height: 15),
                    ],
                  ),
                ),
              ],
            );
          },
          onPageChanged: (index) async {},
        ),
      ],
    );
  }
}
