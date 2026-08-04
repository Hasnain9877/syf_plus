import 'package:syfplus/features/video_challenge/video_challenge_pages.dart';
import 'dart:async';

import 'package:animations/animations.dart';
import 'package:flutter/foundation.dart';
import 'package:syfplus/pages/voting/contest_list_screen.dart';
import '../livestream/liveuserlist.dart';
import '../pages/bottombarpages/chat.dart';
import '../pages/bottombarpages/search.dart';
import '../pages/login.dart';
import '../events/pages/events_home_page.dart';
import '../remittance/pages/remittance_home_page.dart';
import '/feed/feed_details.dart';
import '/pages/content_widget/follow_unfollow_button.dart';
import '/pages/content_widget/repost_button.dart';
import '../pages/content_widget/bookmark_widget.dart';
import '../pages/content_widget/like_widget.dart';
import '/model/chatmodel/conversionmodel.dart';
import '/pages/bottombar.dart';
import '/pages/gallery_image_video.dart';
import '/pages/notificationpage.dart';
import '../pages/short_pages.dart';
import '/pages/storyviewpage.dart';
import '/pages/suggestion_user_list.dart';
import '/provider/chatprovider.dart';
import '/provider/comment_provider.dart';
import '/provider/report_reason_provider.dart';
import 'package:flutter/material.dart';
import 'package:syfplus/market/pages/market_home_page.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/icons/carbon.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:provider/provider.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import '/pages/bottombarpages/profile.dart';
import '/feed/feedprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/myimage.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import '../features/feed/services/feed_service.dart';
import '../features/feed/widgets/post_card.dart';
import '../view/vote/widget/vote_banner_button.dart';

class Feeds extends StatefulWidget {
  const Feeds({super.key});

  @override
  State<Feeds> createState() => _FeedsState();
}

class _FeedsState extends State<Feeds> {
  late FeedProvider feedProvider;
  late FeedService feedService;
  final ScrollController _scrollController = ScrollController();
  final ScrollController _storyScrollController = ScrollController();
  late ChatProvider chatProvider;
  final ScrollController _suggestionScrollController = ScrollController();
  final ScrollController _suggestionReelScrollController = ScrollController();
  late Future<List<ConversionModel>> _conversationFuture;

  @override
  void initState() {
    super.initState();
    feedProvider = Provider.of<FeedProvider>(context, listen: false);
    feedService = FeedService(feedProvider);
    chatProvider = Provider.of<ChatProvider>(context, listen: false);

    _scrollController.addListener(_scrollListener);
    _storyScrollController.addListener(_storyScrollListener);
    _suggestionScrollController.addListener(_suggestionScrollListener);
    _suggestionReelScrollController.addListener(_suggestionReelScrollListener);
    getApi();
  }

  int getStoryIndexByUserId() {
    if (feedProvider.storyList == null || feedProvider.storyList!.isEmpty) {
      return -1;
    }

    return feedProvider.storyList!.indexWhere(
      (e) => e.id.toString() == Constant.userID,
    );
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (feedProvider.currentPage ?? 0) < (feedProvider.totalPage ?? 0)) {
      feedProvider.setLoadMore(true);
      feedService.fetchFeed(feedProvider.currentPage ?? 0);
    }
  }

  void _storyScrollListener() {
    if (!_storyScrollController.hasClients) return;
    if (_storyScrollController.offset >=
            _storyScrollController.position.maxScrollExtent &&
        !_storyScrollController.position.outOfRange &&
        (feedProvider.currentStoryPage ?? 0) <
            (feedProvider.totalStoryPage ?? 0)) {
      feedProvider.setStoryLoadMore(true);
      feedService.fetchStories(feedProvider.currentStoryPage ?? 0);
    }
  }

  void _suggestionScrollListener() {
    if (!_suggestionScrollController.hasClients) return;
    if (_suggestionScrollController.offset >=
            _suggestionScrollController.position.maxScrollExtent &&
        !_suggestionScrollController.position.outOfRange &&
        (feedProvider.currentSuggestionPage ?? 0) <
            (feedProvider.totalSuggestionPage ?? 0)) {
      feedProvider.setSuggestioLoadMore(true);
      feedService.fetchSuggestions(feedProvider.currentSuggestionPage ?? 0);
    }
  }

  void _suggestionReelScrollListener() {
    if (!_suggestionReelScrollController.hasClients) return;
    if (_suggestionReelScrollController.offset >=
            _suggestionReelScrollController.position.maxScrollExtent &&
        !_suggestionReelScrollController.position.outOfRange &&
        (feedProvider.currentSuggestionReelPage ?? 0) <
            (feedProvider.totalSuggestionReelPage ?? 0)) {
      feedProvider.setSuggestionReelLoadMore(true);
      feedService.fetchSuggestedReels(feedProvider.currentSuggestionReelPage ?? 0);
    }
  }

  void getApi() {
    feedService.loadInitial();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _storyScrollController.removeListener(_storyScrollListener);
    _suggestionScrollController.removeListener(_suggestionScrollListener);
    _suggestionReelScrollController.removeListener(_suggestionReelScrollListener);
    _scrollController.dispose();
    _storyScrollController.dispose();
    _suggestionScrollController.dispose();
    _suggestionReelScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: appBar(),
      body: Consumer<FeedProvider>(
        builder: (context, feedprovider, child) {
          return RefreshIndicator(
            backgroundColor: colorPrimaryDark,
            color: white,
            displacement: 70,
            edgeOffset: 1.0,
            triggerMode: RefreshIndicatorTriggerMode.anywhere,
            strokeWidth: 3,
            onRefresh: () async {
              await feedService.refresh();
            },
            child: Center(child: buildFeed()),
          );
        },
      ),
    );
  }

  /* My App Bar */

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

  Widget _buildStoryData() {
    if (feedProvider.loadingStory && !feedProvider.loadMoreStory) {
      return _buildStoryShimmer();
    } else {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        controller: _storyScrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
        child: Row(
          spacing: 20,
          children: [
            _buildStory(),
            if (feedProvider.loadMoreStory)
              SizedBox(height: 50, child: Utils.pageLoader(context))
            else
              const SizedBox.shrink(),
          ],
        ),
      );
    }
  }

  Widget _buildStory() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        crossAxisAlignment: .start,
        spacing: 10,
        children: [
          InkWell(
            splashColor: transparent,
            focusColor: transparent,
            hoverColor: transparent,
            highlightColor: transparent,
            onTap: () {
              if (Utils.checkLoginUser(context)) {
                final stIndex = getStoryIndexByUserId();
                if (stIndex >= 0 &&
                    feedProvider.storyList != null &&
                    feedProvider.storyList!.isNotEmpty) {
                  Utils.navigatePage(
                    context,
                    StoryViewPage(
                      typeStory: "feed",
                      storyIndex: getStoryIndexByUserId(),
                      storyList: feedProvider.storyList ?? [],
                    ),
                    "2",
                  );
                } else {
                  Utils.navigatePage(
                    context,
                    GalleryImageVideo(uploadType: "story"),
                    "2",
                  );
                }
              }
            },
            child: Column(
              crossAxisAlignment: .center,
              mainAxisAlignment: .start,
              spacing: 8,
              children: [
                Stack(
                  children: [
                    if (Constant.userImage != null &&
                        (Constant.userImage ?? "").isNotEmpty)
                      AnimatedContainer(
                        duration: Duration(milliseconds: 600),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: transparent,
                          border: Border.all(
                            width: 3,
                            color: green,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: MyNetworkImage(
                          height: 68,
                          width: 68,
                          radius: 200,
                          fit: BoxFit.cover,
                          imagePath: Constant.userImage ?? "",
                        ),
                      )
                    else
                      MyImage(
                        height: 80,
                        width: 80,
                        color: white,
                        imagePath: "ic_user.png",
                      ),
                    Positioned(bottom: 0, right: 0, child: _buildAddStory()),
                  ],
                ),
                SizedBox(
                  width: 80,
                  child: MyText(
                    color: gray,
                    multilanguage: true,
                    text: "your_story",
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textMedium,
                    maxline: 1,
                    fontwaight: FontWeight.w400,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),

          if (feedProvider.storyList != null &&
              (feedProvider.storyList?.length ?? 0) > 0)
            Row(
              spacing: 10,
              crossAxisAlignment: .start,
              children: List.generate(feedProvider.storyList?.length ?? 0, (
                index,
              ) {
                final storyListData = feedProvider.storyList?[index];
                return (Constant.userID == (storyListData?.id.toString() ?? ""))
                    ? const SizedBox.shrink()
                    : InkWell(
                        splashColor: transparent,
                        focusColor: transparent,
                        hoverColor: transparent,
                        highlightColor: transparent,
                        onTap: () {
                          if (storyListData?.contentType == 1) {
                            Utils.navigatePage(
                              context,
                              StoryViewPage(
                                typeStory: "feed",
                                storyIndex: index,
                                storyList: feedProvider.storyList ?? [],
                              ),
                              "2",
                            );
                          } else {
                            Utils.jumpToMultiLive(
                              context: context,
                              isHost: false,
                              userId: Constant.userID ?? "",
                              roomId:
                                  storyListData?.liveUserData?[0].roomId ?? "",
                              userImage: Constant.userImage ?? "",
                              userName: ((Constant.fullName ?? "").isEmpty)
                                  ? Constant.channelName ?? ""
                                  : Constant.fullName ?? "",
                            );
                          }
                        },
                        child: SizedBox(
                          width: 80,
                          child: Column(
                            crossAxisAlignment: .center,
                            mainAxisAlignment: .start,
                            spacing: 11,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  kIsWeb
                                      ? (storyListData?.contentType == 2)
                                            ? Container(
                                                padding: const EdgeInsets.all(
                                                  4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: black,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    width: 3,
                                                    color: black,
                                                    style: BorderStyle.solid,
                                                  ),
                                                ),
                                                child: Container(
                                                  padding: const EdgeInsets.all(
                                                    8,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: gray.withValues(
                                                      alpha: 0.3,
                                                    ),
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      width: 3,
                                                      color: black,
                                                      style: BorderStyle.solid,
                                                    ),
                                                  ),
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: transparent,
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        width: 1,
                                                        color: white,
                                                        style:
                                                            BorderStyle.solid,
                                                      ),
                                                    ),
                                                    child: MyNetworkImage(
                                                      height: 60,
                                                      width: 60,
                                                      radius: 200,
                                                      fit: BoxFit.cover,
                                                      imagePath:
                                                          storyListData
                                                              ?.image ??
                                                          "",
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : Padding(
                                                padding: const EdgeInsets.all(
                                                  4,
                                                ),
                                                child: MyNetworkImage(
                                                  height: 78,
                                                  width: 78,
                                                  radius: 200,
                                                  fit: BoxFit.cover,
                                                  imagePath:
                                                      storyListData?.image ??
                                                      "",
                                                ),
                                              )
                                      : Utils.gradientBorder(
                                          radius: 200,
                                          height: 78,
                                          width: 78,
                                          child:
                                              (storyListData?.contentType == 2)
                                              ? Container(
                                                  padding: const EdgeInsets.all(
                                                    4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: black,
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      width: 3,
                                                      color: black,
                                                      style: BorderStyle.solid,
                                                    ),
                                                  ),
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(8),
                                                    decoration: BoxDecoration(
                                                      color: gray.withValues(
                                                        alpha: 0.3,
                                                      ),
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        width: 3,
                                                        color: black,
                                                        style:
                                                            BorderStyle.solid,
                                                      ),
                                                    ),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: transparent,
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                          width: 1,
                                                          color: white,
                                                          style:
                                                              BorderStyle.solid,
                                                        ),
                                                      ),
                                                      child: MyNetworkImage(
                                                        height: 60,
                                                        width: 60,
                                                        radius: 200,
                                                        fit: BoxFit.cover,
                                                        imagePath:
                                                            storyListData
                                                                ?.image ??
                                                            "",
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              : Padding(
                                                  padding: const EdgeInsets.all(
                                                    4,
                                                  ),
                                                  child: MyNetworkImage(
                                                    height: 78,
                                                    width: 78,
                                                    radius: 200,
                                                    fit: BoxFit.cover,
                                                    imagePath:
                                                        storyListData?.image ??
                                                        "",
                                                  ),
                                                ),
                                        ),
                                  if (storyListData?.contentType == 2)
                                    Positioned(
                                      bottom: -5,
                                      right: 20,
                                      left: 20,
                                      child: InkWell(
                                        onTap: () {},
                                        child: AnimatedContainer(
                                          duration: Duration(milliseconds: 500),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.rectangle,
                                            color: colorPrimary,
                                            border: Border.all(
                                              width: 1.5,
                                              color: white,
                                              style: BorderStyle.solid,
                                            ),
                                          ),
                                          child: MyText(
                                            color: white,
                                            multilanguage: true,
                                            text: "live",
                                            textalign: TextAlign.center,
                                            fontsizeNormal: Dimens.textSmall,
                                            maxline: 1,
                                            fontwaight: FontWeight.w400,
                                            overflow: TextOverflow.ellipsis,
                                            fontstyle: FontStyle.normal,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              MyText(
                                color: white,
                                multilanguage: false,
                                text: storyListData?.fullName == ""
                                    ? storyListData?.userName ?? ""
                                    : storyListData?.fullName ?? "",
                                textalign: TextAlign.center,
                                fontsizeNormal: Dimens.textMedium,
                                maxline: 1,
                                fontwaight: FontWeight.w400,
                                overflow: TextOverflow.ellipsis,
                                fontstyle: FontStyle.normal,
                              ),
                            ],
                          ),
                        ),
                      );
              }),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }

  /* Add button code */
  Widget _buildAddStory() {
    return InkWell(
      splashColor: transparent,
      focusColor: transparent,
      highlightColor: transparent,
      hoverColor: transparent,
      onTap: () {
        if (Utils.checkLoginUser(context)) {
          Utils.navigatePage(
            context,
            GalleryImageVideo(uploadType: "story"),
            "2",
          );
        }
      },
      child: Container(
        height: 24,
        width: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorPrimary,
          border: Border.all(width: 1, color: white, style: BorderStyle.solid),
        ),
        child: const Icon(Icons.add, size: 20, color: white),
      ),
    );
  }

  Widget _buildStoryShimmer() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 14),
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        crossAxisAlignment: .start,
        spacing: 10,
        children: [
          Column(
            crossAxisAlignment: .center,
            mainAxisAlignment: .start,
            spacing: 14,
            children: [
              Stack(
                children: [
                  Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: transparent,
                      border: Border.all(
                        width: 1,
                        color: white,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: CustomWidget.circular(height: 80, width: 80),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      height: 24,
                      width: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorPrimary,
                        border: Border.all(
                          width: 1,
                          color: white,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: const Icon(Icons.add, size: 20, color: white),
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: 80,
                child: CustomWidget.roundcorner(height: 10, width: 80),
              ),
            ],
          ),
          Row(
            spacing: 10,
            crossAxisAlignment: .start,
            children: List.generate(10, (index) {
              return Column(
                crossAxisAlignment: .center,
                mainAxisAlignment: .start,
                spacing: 14,
                children: [
                  Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: transparent,
                      border: Border.all(
                        width: 1,
                        color: white,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: CustomWidget.circular(height: 80, width: 80),
                  ),
                  SizedBox(
                    width: 80,
                    child: CustomWidget.roundcorner(height: 10, width: 80),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  /* Story data END */

  /* ===== App Icons Row (Camera / Market / Send / Vote / Event) ===== */

  Widget _appIcon(String assetPath, double size) {
    return Image.asset(assetPath, height: size, width: size);
  }

  Widget _buildIconsRow() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final iconSize = (constraints.maxWidth / 5).clamp(48.0, 80.0);
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      if (Constant.userID == null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Login(),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LiveUserList(),
                          ),
                        );
                      }
                    },
                    child: Icon(Icons.live_tv, size: 36, color: white),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          settings: const RouteSettings(name: '/syf-market'),
                          builder: (_) => const MarketHomePage(),
                        ),
                      );
                    },
                    child: _appIcon("assets/voting_icons/market.png", iconSize),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RemittanceHomePage(),
                        ),
                      );
                    },
                    child: Container(
                      width: iconSize * .62,
                      height: iconSize * .62,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD81B60),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: iconSize * .30,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ContestListScreen(),
                        ),
                      );
                    },
                    child: _appIcon("assets/appicon/Vote.png", iconSize),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (Constant.userID == null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const Login()),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EventsHomePage(),
                          ),
                        );
                      }
                    },
                    child: _appIcon("assets/appicon/Envent.png", iconSize),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  /* ===== App Icons Row END ===== */

  Widget buildFeed() {
    if (feedProvider.loading && !feedProvider.loadMore) {
      return SingleChildScrollView(
        child: Column(children: [_buildStoryShimmer(), shimmer()]),
      );
    } else {
      if (feedProvider.feedPostList != null &&
          (feedProvider.feedPostList?.length ?? 0) > 0) {
        return buildFeedItem();
      } else {
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: 600),
          child: const NoData(),
        );
      }
    }
  }

  Widget buildFeedItem() {
    final feedLength = feedProvider.feedPostList?.length ?? 0;
    bool showSuggestedUsers =
        Constant.userID != null || feedProvider.suggestionUserList != null;

    bool showSuggestedReels =
        Constant.userID != null || feedProvider.shortVideoList != null;

    const int suggestedUserAfterFeedIndex = 2;
    const int suggestedReelAfterFeedIndex = 6;

    int extraCount = 0;
    if (showSuggestedUsers) extraCount++;
    if (showSuggestedReels) extraCount++;

    int totalItemCount = feedLength + extraCount;


    return ListView.separated(
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      controller: _scrollController,
      // shrinkWrap: true,
      // physics: const NeverScrollableScrollPhysics(),
      itemCount: totalItemCount + 4,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildStoryData();
        }

        if (index == 1) {
          return _buildIconsRow();
        }

        if (index == 2) {
          return const SizedBox.shrink();
        }

        if (index > totalItemCount + 2) {
          return (feedProvider.loadMore)
              ? SizedBox(height: 50, child: Utils.pageLoader(context))
              : const SizedBox.shrink();
        }

        if (index > 0) {
          index = index - 3;
        }

        int feedIndex = index;

        /// 🔹 INSERTED WIDGETS
        if (showSuggestedUsers && index == suggestedUserAfterFeedIndex) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              suggestedUserList(),
              const SizedBox(height: 10),
              Center(child: Utils.showBannerAd(context)),
            ],
          );
        }

        /// 🔹 Suggested Reels
        if (showSuggestedReels &&
            index ==
                suggestedReelAfterFeedIndex + (showSuggestedUsers ? 1 : 0)) {
          return Column(
            children: [
              Center(child: Utils.showBannerAd(context)),
              const SizedBox(height: 10),
              suggestedReel(),
            ],
          );
        }

        /// 🔹 Adjust feed index
        if (showSuggestedUsers && index > suggestedUserAfterFeedIndex) {
          feedIndex--;
        }

        if (showSuggestedReels &&
            index >
                suggestedReelAfterFeedIndex + (showSuggestedUsers ? 1 : 0)) {
          feedIndex--;
        }

        /// 🔹 Safety check
        if (feedIndex < 0 || feedIndex >= feedLength) {
          return const SizedBox.shrink();
        }

        final feedItem = feedProvider.feedPostList![feedIndex];

        /// 🔹 AD OR NORMAL FEED (API CONTROLLED)
        if (feedItem.isAd == 1) {
          return _adsWidget(feedIndex);
        }
        return Column(
          children: [
            if (feedIndex > 0 && (feedIndex + 1) % 5 == 0) ...[
              Center(child: Utils.showNativeAd(context)),
              const SizedBox(height: 10),
            ],
            _buildFeedContent(feedIndex),
          ],
        );
      },
    );
  }

  /* Feed Content Widget */
  Widget _buildFeedContent(int index) {
    return OpenContainer(
      transitionType: ContainerTransitionType.fadeThrough,
      tappable: true,
      transitionDuration: Duration(milliseconds: 1000),
      closedColor: transparent,
      openColor: transparent,
      openBuilder: (context, action) => FeedDetails(
        feedId: feedProvider.feedPostList?[index].id.toString() ?? "",
      ),
      closedBuilder: (context, action) => _buildFeedItemData(index),
    );
  }

  Widget _buildFeedItemData(int indexItem) {
    final post = feedProvider.feedPostList![indexItem];
    return PostCard(
      post: post,
      index: indexItem,
      feedProvider: feedProvider,
      onProfileTap: () {
        if (Constant.userID == post.userId.toString()) {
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
              toUserId: post.userId.toString(),
              isAd: post.isAd ?? 0,
            ),
            "2",
          );
        }
      },
      onReportTap: () {
        final reportProvider = Provider.of<ReportReasonProvider>(
          context,
          listen: false,
        );
        FocusManager.instance.primaryFocus?.unfocus();
        reportProvider.clearProvider();
        Utils.addReportDialog(
          context: context,
          contentType: "feed",
          reelId: post.id.toString(),
          reportUserId: post.userId.toString(),
        );
      },
    );
  }

  /* Ads widget */

  Widget _adsWidget(int index) {
    final feedLi = feedProvider.feedPostList?[index];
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
                          RepostBadge(
                            visible: feedLi?.isRepost == 1,
                            repostedByName: feedLi?.repostedByName,
                          ),
                        ],
                      ),
                      MyText(
                        color: gray,
                        multilanguage: false,
                        text: Utils.timeAgoCustom(
                          feedLi?.createdAt.toString() ?? "",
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
          feedAdsList: feedProvider.feedPostList ?? [],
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
                                      feedProvider.feedPostList ?? [],
                                );
                              },
                            );
                          },
                        ),
                        if (feedLi?.isAd == 0)
                          RepostButton(
                            contentId: feedLi?.id.toString() ?? '',
                            contentType: '3',
                            ownerUserId: feedLi?.userId.toString() ?? '',
                            initiallyReposted: feedLi?.isUserRepost == 1,
                            initialCount: feedLi?.totalRepost ?? 0,
                            size: 25,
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
                                        feedProvider.feedPostList ?? [],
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
          return Utils.buildFeedShimmer(context);
        }),
      ),
    );
  }

  /* reel list ui */

  Widget suggestedReel() {
    if (feedProvider.loadingSuggestionReel &&
        !feedProvider.loadMoreSuggestionReel) {
      return Utils.pageLoader(context);
    } else {
      if (feedProvider.shortVideoList != null &&
          (feedProvider.shortVideoList?.length ?? 0) > 0) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: Column(
            crossAxisAlignment: .start,
            mainAxisAlignment: .start,
            spacing: 4,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: MyText(
                  color: white,
                  multilanguage: true,
                  text: "suggested_reels",
                  textalign: TextAlign.left,
                  fontsizeNormal: Dimens.textMedium,
                  maxline: 1,
                  fontwaight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ),
              SingleChildScrollView(
                padding: EdgeInsets.zero,
                controller: _suggestionReelScrollController,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    Row(
                      crossAxisAlignment: .start,
                      mainAxisAlignment: .start,
                      spacing: 10,
                      children: List.generate(
                        feedProvider.shortVideoList?.length ?? 0,
                        (index) {
                          final list = feedProvider.shortVideoList?[index];
                          return InkWell(
                            splashColor: transparent,
                            focusColor: transparent,
                            highlightColor: transparent,
                            hoverColor: transparent,
                            onTap: () {
                              Utils.navigatePage(
                                context,
                                ShortPages(
                                  initialIndex: index,
                                  shortType: "following",
                                  reelTabIndex: "2",
                                  reelId: list?.id.toString() ?? "",
                                ),
                                "2",
                              );
                            },
                            child: MyNetworkImage(
                              height: 200,
                              width: 120,
                              radius: 8,
                              imagePath: (list?.isAd == 0)
                                  ? (list?.portraitImg ?? "")
                                  : list?.image ?? "",
                              fit: BoxFit.cover,
                            ),
                          );
                        },
                      ),
                    ),
                    if (feedProvider.loadMoreSuggestionReel)
                      Utils.pageLoader(context)
                    else
                      const SizedBox.shrink(),
                  ],
                ),
              ),
            ],
          ),
        );
      } else {
        return const SizedBox.shrink();
      }
    }
  }

  /*other user lisy */

  Widget suggestedUserList() {
    if (feedProvider.loadingSuggestion && !feedProvider.loadMoreSuggestion) {
      return Utils.pageLoader(context);
    } else {
      if (feedProvider.suggestionUserList != null &&
          (feedProvider.suggestionUserList?.length ?? 0) > 0) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
          child: Column(
            crossAxisAlignment: .start,
            mainAxisAlignment: .start,
            spacing: 4,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Row(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Expanded(
                      child: MyText(
                        color: white,
                        multilanguage: true,
                        text: "suggested_for_you",
                        textalign: TextAlign.left,
                        fontsizeNormal: Dimens.textMedium,
                        maxline: 1,
                        fontwaight: FontWeight.w500,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ),
                    InkWell(
                      splashColor: transparent,
                      focusColor: transparent,
                      highlightColor: transparent,
                      hoverColor: transparent,
                      onTap: () {
                        Utils.navigatePage(context, SuggestionUserList(), "2");
                      },
                      child: MyText(
                        color: colorPrimary,
                        multilanguage: true,
                        text: "see_all",
                        textalign: TextAlign.left,
                        fontsizeNormal: Dimens.textMedium,
                        maxline: 1,
                        fontwaight: FontWeight.w500,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ),
                  ],
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .start,
                  spacing: 10,
                  children: List.generate(
                    feedProvider.suggestionUserList?.length ?? 0,
                    (index) {
                      final suggestionList =
                          feedProvider.suggestionUserList?[index];
                      return Stack(
                        children: [
                          AnimatedContainer(
                            width: 150,
                            padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                            duration: const Duration(milliseconds: 600),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: blackFeed,
                              border: Border.all(
                                width: 0.5,
                                style: BorderStyle.solid,
                                color: borderStyle,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: .center,
                              mainAxisAlignment: .start,
                              spacing: 4,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      width: 1,
                                      style: BorderStyle.solid,
                                      color: borderStyle,
                                    ),
                                  ),
                                  child: MyNetworkImage(
                                    height: 76,
                                    width: 76,
                                    radius: 200,
                                    imagePath: suggestionList?.image ?? "",
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Row(
                                  crossAxisAlignment: .center,
                                  mainAxisAlignment: .center,
                                  children: [
                                    Flexible(
                                      fit: FlexFit.loose,
                                      child: MyText(
                                        color: white,
                                        multilanguage: false,
                                        text:
                                            ((suggestionList?.fullName ?? "")
                                                .isEmpty)
                                            ? (suggestionList?.userName ?? "")
                                            : suggestionList?.fullName ?? "",
                                        fontsizeNormal: Dimens.textSmall,
                                        maxline: 1,
                                        fontwaight: FontWeight.w500,
                                        overflow: TextOverflow.ellipsis,
                                        fontstyle: FontStyle.normal,
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    if (suggestionList?.isVerified == 1)
                                      Icon(
                                        Icons.verified,
                                        size: 20,
                                        color: blue,
                                      ),
                                  ],
                                ),
                                SizedBox(height: 2),
                                InkWell(
                                  focusColor: transparent,
                                  splashColor: transparent,
                                  highlightColor: transparent,
                                  hoverColor: transparent,
                                  onTap: () async {
                                    if (Utils.checkLoginUser(context)) {
                                      await feedProvider
                                          .getSuggestionFollowUnFollow(
                                            index,
                                            suggestionList?.id.toString() ?? "",
                                          );
                                    }
                                  },
                                  child: AnimatedContainer(
                                    width: MediaQuery.sizeOf(context).width,
                                    duration: Duration(milliseconds: 1000),
                                    padding: const EdgeInsets.fromLTRB(
                                      14,
                                      8,
                                      14,
                                      8,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: colorAccent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: MyText(
                                      color: white,
                                      multilanguage: true,
                                      text: "follow",
                                      textalign: TextAlign.center,
                                      fontsizeNormal: Dimens.textMedium,
                                      maxline: 1,
                                      fontwaight: FontWeight.w400,
                                      overflow: TextOverflow.ellipsis,
                                      fontstyle: FontStyle.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 4,
                            child: InkWell(
                              splashColor: transparent,
                              focusColor: transparent,
                              highlightColor: transparent,
                              hoverColor: transparent,
                              onTap: () async {
                                if (Utils.checkLoginUser(context)) {
                                  await feedProvider.getRemoveUser(
                                    0,
                                    index,
                                    removeUserId:
                                        suggestionList?.id.toString() ?? "",
                                  );
                                }
                              },
                              child: const Icon(
                                Icons.close,
                                size: 20,
                                color: gray,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      } else {
        return const SizedBox.shrink();
      }
    }
  }
}
