import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:syfplus/pages/login.dart';
import '../../livestream/liveuserlist.dart';
import '../../events/pages/events_home_page.dart';
import '../../remittance/pages/remittance_home_page.dart';
import '../../provider/location_provider.dart';
import '../../utils/adhelper.dart';
import '../../utils/dimens.dart';
import '../../widget/mytext.dart';
import '../../features/video_challenge/video_challenge_pages.dart';
import '../notificationpage.dart';
import '../voting/contest_list_screen.dart';
import '/pages/content_widget/other_widget.dart';
import '/pages/content_widget/tab_widget.dart';
import '/provider/shortprovider.dart';
import '/provider/tab_widget_provider.dart';
import '/reels/createreels.dart';
import '/utils/customwidget.dart';
import '/utils/utils.dart';
import '/utils/constant.dart';
import '/widget/mynetworkimg.dart';
import '/widget/nopost.dart';
import 'package:flutter/material.dart';
import 'package:syfplus/market/pages/market_home_page.dart';
import '/pages/reelsplayer.dart';
import '/utils/color.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/bi.dart';
import 'package:preload_page_view/preload_page_view.dart';
import 'package:provider/provider.dart';
import 'chat.dart';
import 'search.dart';

class _FeedEntry {
  final bool isAd;
  final int reelIndex;
  final NativeAd? ad;
  _FeedEntry.reel(this.reelIndex) : isAd = false, ad = null;
  _FeedEntry.ad(this.ad) : isAd = true, reelIndex = -1;
}

class Shorts extends StatefulWidget {
  const Shorts({super.key});

  @override
  State<Shorts> createState() => ShortsState();
}

class ShortsState extends State<Shorts> {
  late ShortProvider shortProvider;
  late TabWidgetProvider tabWidgetProvider;
  late LocationProvider locationProvider;

  /// Tracks the active tab to detect real changes in [_onTabChanged].
  int? _previousTabIndex;

  /// Incremented on every tab change; guards against stale async completions.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    AdHelper.preloadNativeAds();

    shortProvider = Provider.of<ShortProvider>(context, listen: false);
    tabWidgetProvider = Provider.of<TabWidgetProvider>(context, listen: false);
    locationProvider = Provider.of<LocationProvider>(context, listen: false);

    _previousTabIndex = tabWidgetProvider.tabValueIndex;
    tabWidgetProvider.addListener(_onTabChanged);

    getApi();
  }

  /// Called whenever [TabWidgetProvider] notifies — only reacts to real tab changes.
  void _onTabChanged() {
    final current = tabWidgetProvider.tabValueIndex;
    if (current != _previousTabIndex) {
      _previousTabIndex = current;
      _handleTabChange();
    }
  }

  /// Fetches data for the newly selected tab.
  /// For tab 3 (nearby) it requests location first.
  Future<void> _handleTabChange() async {
    final generation = ++_generation;
    final tabIndex = tabWidgetProvider.tabValueIndex;

    // Tab 2 (following) requires login — let the existing tab_widget login
    // redirect run; bail out here so we don't call the API unauthenticated.
    if (tabIndex == 2 &&
        (Constant.userID == null || (Constant.userID ?? "").isEmpty)) {
      return;
    }

    shortProvider.clearProvider();

    if (tabIndex == 3) {
      shortProvider.loading = true;
      shortProvider.providerNoti();

      locationProvider.clearProvider();
      await locationProvider.fetchCurrentLocation();
    }

    if (generation != _generation) return;

    await shortProvider.getShortList(
      tabIndex.toString(),
      1,
      latitude: locationProvider.latitude,
      longitude: locationProvider.longitude,
    );
  }

  Future<void> getApi() async {
    _previousTabIndex = tabWidgetProvider.tabValueIndex;

    if (shortProvider.shortVideoList != null &&
        shortProvider.shortVideoList!.isNotEmpty) {
      return;
    }

    await shortProvider.getShortList(
      tabWidgetProvider.tabValueIndex.toString(),
      1,
      latitude: locationProvider.latitude,
      longitude: locationProvider.longitude,
    );
  }

  Future _fetchAllShort() async {
    int nextPage = (shortProvider.currentPage ?? 0) + 1;
    if ((shortProvider.currentPage ?? 0) <= (shortProvider.totalPage ?? 0) &&
        nextPage <= (shortProvider.totalPage ?? 0)) {
      await shortProvider.getShortList(
        tabWidgetProvider.tabValueIndex.toString(),
        nextPage,
        latitude: locationProvider.latitude,
        longitude: locationProvider.longitude,
      );
    }
  }

  @override
  void dispose() {
    tabWidgetProvider.removeListener(_onTabChanged);
    tabWidgetProvider.clearProvider();
    for (final ad in _resolvedSlots.values) {
      ad?.dispose();
    }

    // shortProvider.clearProvider();
    super.dispose();
  }

  AppBar appBar() {
    return AppBar(
      surfaceTintColor: transparent,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: transparent,
        systemNavigationBarColor: transparent,
      ),
      backgroundColor: appbgcolor,
      // leading: badges.Badge(
      //   badgeAnimation: badges.BadgeAnimation.fade(
      //     curve: Curves.bounceInOut,
      //     animationDuration: Duration(milliseconds: 400),
      //   ),
      //   position: badges.BadgePosition.topEnd(top: 12, end: 12),
      //   showBadge: false,
      //   child: IconButton(
      //     icon: const Icon(Icons.favorite_border, size: 22, color: white),
      //     onPressed: () {
      //       if (Utils.checkLoginUser(context)) {
      //         Utils.navigatePage(context, NotificationPage(), "2");
      //       }
      //     },
      //   ),
      // ),
      // leading: InkWell(
      //   splashColor: transparent,
      //   focusColor: transparent,
      //   highlightColor: transparent,
      //   hoverColor: transparent,
      //   onTap: () {
      //     if (Utils.checkLoginUser(context)) {
      //       Utils.navigatePage(
      //         context,
      //         GalleryImageVideo(uploadType: "feed"),
      //         "2",
      //       );
      //     }
      //   },
      //   child: const Icon(Icons.add, size: 22, color: white),
      // ),
      title: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: MyText(
          text: "appname",
          isStyle: true,
          multilanguage: true,
          style: GoogleFonts.carattere(
            color: white,
            fontSize: Dimens.textExtraBig,
            fontStyle: FontStyle.normal,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      centerTitle: false,
      actions: [
        IconButton(
          tooltip: 'Video Challenge',
          onPressed: () {
            if (Utils.checkLoginUser(context)) {
              Utils.navigatePage(context, const VideoChallengeHomePage(), "2");
            }
          },
          icon: Icon(Icons.emoji_events_outlined, color: white, size: 24),
        ),
        IconButton(
          onPressed: () {
            if (Utils.checkLoginUser(context)) {
              Utils.navigatePage(context, NotificationPage(), "2");
            }
          },
          icon: Icon(Icons.notifications_none_rounded, color: white, size: 24),
        ),
        IconButton(
          onPressed: () {
            if (Utils.checkLoginUser(context)) {
              Utils.navigatePage(context, ChatPage(), "2");
            }
          },
          icon: Icon(Icons.chat_bubble_outline_rounded, color: white, size: 24),
        ),
        IconButton(
          onPressed: () {
            Utils.navigatePage(context, Search(), "2");
          },
          icon: Icon(Icons.search, color: white, size: 24),
        ),
        //   InkWell(
        //     splashColor: transparent,
        //     focusColor: transparent,
        //     highlightColor: transparent,
        //     hoverColor: transparent,
        //     onTap: () {
        //       if (Utils.checkLoginUser(context)) {
        //         Utils.navigatePage(context, ChatPage(), "2");
        //       }
        //     },
        //     child: Iconify(Bi.send, color: white, size: 24),
        //   ),
        SizedBox(width: 12),
      ],
    );
  }

  Widget _buildIconsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(builder: (context, constraints) {
        final iconSize = (constraints.maxWidth / 5).clamp(48.0, 80.0);
        return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          GestureDetector(onTap: () {
            if (Constant.userID == null) { Navigator.push(context, MaterialPageRoute(builder: (_) => const Login())); }
            else { Navigator.push(context, MaterialPageRoute(builder: (_) => const LiveUserList())); }
          }, child: const Icon(Icons.live_tv, size: 36, color: white)),
          GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(settings: const RouteSettings(name: '/syf-market'), builder: (_) => const MarketHomePage())), child: _appIcon('assets/voting_icons/market.png', iconSize)),
          GestureDetector(onTap: () {
            if (Constant.userID == null) { Navigator.push(context, MaterialPageRoute(builder: (_) => const Login())); }
            else { Navigator.push(context, MaterialPageRoute(builder: (_) => const RemittanceHomePage())); }
          }, child: Container(width: iconSize * .62, height: iconSize * .62, decoration: const BoxDecoration(color: Color(0xFFD81B60), shape: BoxShape.circle), child: Icon(Icons.send_rounded, color: Colors.white, size: iconSize * .30))),
          GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContestListScreen())), child: _appIcon('assets/appicon/Vote.png', iconSize)),
          GestureDetector(onTap: () {
            if (Constant.userID == null) { Navigator.push(context, MaterialPageRoute(builder: (_) => const Login())); }
            else { Navigator.push(context, MaterialPageRoute(builder: (_) => const EventsHomePage())); }
          }, child: _appIcon('assets/appicon/Envent.png', iconSize)),
        ]);
      }),
    );
  }

  Widget _appIcon(String assetPath, double size) => Image.asset(assetPath, height: size, width: size);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: appBar(),
      body: Consumer2<ShortProvider, TabWidgetProvider>(
        builder: (context, shortprovider, tabProvider, child) {
          bool isShowTAB =
              tabProvider.tabValueIndex == 2 || tabProvider.tabValueIndex == 3;
          return Column(
            children: [
              _buildIconsRow(),
              const SizedBox(height: 10),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    shortprovider.clearProvider();
                    await getApi();
                  },
                  backgroundColor: blackTransparent,
                  color: white,
                  child: Stack(
                    children: [
                      _buildShort(),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 10,
                        child: TabWidget(),
                      ),
                      /* Camera Icon */
                      if (!isShowTAB)
                        Positioned(
                          right: 20,
                          top: 10,
                          child: SafeArea(
                            bottom: false,
                            child: InkWell(
                              splashColor: transparent,
                              focusColor: transparent,
                              highlightColor: transparent,
                              hoverColor: transparent,
                              onTap: () {
                                if (Utils.checkLoginUser(context)) {
                                  Utils.navigatePage(
                                    context,
                                    CreateReels(),
                                    "2",
                                  );
                                }
                              },
                              child: const Iconify(
                                Bi.camera,
                                size: 30,
                                color: white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /* Simple Short */
  Widget _buildShort() {
    if (shortProvider.loading) {
      return shimmer();
    } else {
      if (shortProvider.shortVideoList != null &&
          (shortProvider.shortVideoList?.length ?? 0) > 0) {
        return buildShort();
      } else {
        return const NoPost();
      }
    }
  }

  final Map<int, NativeAd?> _resolvedSlots = {}; // null = permanently skipped
  int _currentPageIndex = 0;
  static const int _lockAheadBuffer =
      2; // resolve slots within N pages of viewer

  List<_FeedEntry> _buildFeed(List reelList) {
    final entries = <_FeedEntry>[];
    int adSlot = 0;
    for (int i = 0; i < reelList.length; i++) {
      entries.add(_FeedEntry.reel(i));
      final isSlotBoundary = (i + 1) % 5 == 0 && i != reelList.length - 1;
      if (isSlotBoundary) {
        final positionIfInserted = entries.length;

        if (_resolvedSlots.containsKey(adSlot)) {
          final ad = _resolvedSlots[adSlot];
          if (ad != null) entries.add(_FeedEntry.ad(ad));
          // if null -> permanently skipped, add nothing
        } else {
          final ad = AdHelper.takeReadyNativeAd();
          if (ad != null) {
            _resolvedSlots[adSlot] = ad;
            entries.add(_FeedEntry.ad(ad));
          } else if (positionIfInserted <=
              _currentPageIndex + _lockAheadBuffer) {
            // user is about to reach this slot and nothing loaded in time -> skip it for good
            _resolvedSlots[adSlot] = null;
          }
          // else: still far enough ahead, leave unresolved and retry on next rebuild
        }
        adSlot++;
      }
    }
    return entries;
  }

  Widget buildShort() {
    final reelList = shortProvider.shortVideoList ?? [];
    final feed = _buildFeed(reelList);

    return PreloadPageView.builder(
      itemCount: feed.length,
      scrollDirection: Axis.vertical,
      preloadPagesCount: 1,
      onPageChanged: (pageIndex) {
        _currentPageIndex = pageIndex;
        final entry = feed[pageIndex];

        AdHelper.preloadNativeAds(); // keep the pool topped up as the user scrolls

        if (!entry.isAd) {
          if (shortProvider.morePage == true &&
              entry.reelIndex >= (reelList.length - 2)) {
            _fetchAllShort();
          }
        }

        // give in-flight loads a moment, then re-resolve upcoming slots
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) setState(() {});
        });
      },
      itemBuilder: (context, pageIndex) {
        final entry = feed[pageIndex];
        if (entry.isAd) {
          return Container(
            color: Colors.black,
            child: Center(child: Utils.showPreloadedNativeAd(entry.ad)),
          );
        }

        final shortItem = reelList[entry.reelIndex];
        if (shortItem.isAd == 1) {
          return _adsWidget(entry.reelIndex);
        }
        return Stack(
          alignment: Alignment.center,
          children: [
            ReelsPlayer(
              contentId: shortItem.id.toString(),
              contenttype: "1",
              index: entry.reelIndex,
              totalViewReels: shortItem.totalView ?? 0,
              thumbnailImg: shortItem.portraitImg.toString(),
              videoUrl: shortItem.streamUrl ?? shortItem.content.toString(),
              hlsUrl: shortItem.hlsUrl,
              qualityUrls: shortItem.qualityUrls,
              type: "1",
              contentWidget: OtherWidget(
                searchItemType: "short",
                isBookMark: false,
                searchList: [],
                shortVideoList: reelList,
                index: entry.reelIndex,
              ),
            ),
            Utils.showGift(index: entry.reelIndex),
          ],
        );
      },
    );
  }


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

  Widget _adsWidget(int index) {
    return Stack(
      children: [
        MyNetworkImage(
          height: MediaQuery.sizeOf(context).height,
          width: MediaQuery.sizeOf(context).width,
          fit: BoxFit.fill,
          radius: 0,
          imagePath: shortProvider.shortVideoList?[index].image ?? "",
        ),
        if ((shortProvider.shortVideoList?[index].contentType ?? "") == 1)
          Positioned(
            bottom: 10,
            left: 10,
            right: 10,
            child: OtherWidget(
              searchItemType: "short",
              isBookMark: false,
              searchList: [],
              shortVideoList: shortProvider.shortVideoList,
              index: index,
            ),
          ),
        if ((shortProvider.shortVideoList?[index].contentType ?? "") == 2)
          ReelsPlayer(
            contentId: shortProvider.shortVideoList?[index].id.toString() ?? "",
            index: index,
            totalViewReels: shortProvider.shortVideoList?[index].totalView ?? 0,
            contenttype: "3",
            videoUrl: shortProvider.shortVideoList?[index].video ?? "",
            thumbnailImg: shortProvider.shortVideoList?[index].image ?? "",
            type: "2",

            contentWidget: OtherWidget(
              searchItemType: "short",
              isBookMark: false,
              searchList: [],
              shortVideoList: shortProvider.shortVideoList,
              index: index,
            ),
          ),
      ],
    );
  }

  /* END */
}
