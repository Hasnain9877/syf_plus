import 'dart:async';
import 'dart:convert';
import 'package:animations/animations.dart';
import '../../model/feedmodel.dart';
import '../../features/creator_studio/pages/creator_studio_home_page.dart';
import '../../features/achievements/achievements_page.dart';
import '../../features/music/pages/artist_application_page.dart';
import '../../features/music/pages/artist_dashboard_page.dart';
import '../../features/artist/data/artist_status_repository.dart';
import '../../features/artist/domain/artist_status.dart';
import '../../features/profile/widgets/profile_action_button.dart';
import '../../features/profile/widgets/profile_app_bar.dart';
import '../../features/profile/widgets/profile_primary_button.dart';
import '../../features/profile/widgets/profile_stat_item.dart';
import '../paid_verification_page.dart';
import '../content_widget/follow_unfollow_button.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:iconify_flutter/icons/ph.dart';
import '../../provider/playerprovider.dart';
import '../uploadfeed.dart';
import '/feed/feed_details.dart';
import '/provider/follow_unfollow_provider.dart';
import '../content_widget/bookmark_widget.dart';
import '../content_widget/like_widget.dart';
import '../myqrcode.dart';
import '/model/chatmodel/chatrequestmodel.dart';
import '/model/chatmodel/conversionmodel.dart';
import '/pages/followfollowinglist.dart';
import '/pages/gallery_image_video.dart';
import '/pages/message.dart';
import '/pages/setting.dart';
import '../short_pages.dart';
import '/pages/storyviewpage.dart';
import '/pages/suggestion_user_list.dart';
import '/pages/updateprofile.dart';
import '/provider/chatprovider.dart';
import '/provider/comment_provider.dart';
import '/provider/gift_provider.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/firebaseconstant.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/nodata.dart';
import 'package:expandable_text/expandable_text.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/carbon.dart';
import 'package:iconify_flutter/icons/material_symbols.dart';
import 'package:flutter/material.dart';
import '/provider/profileprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/widget/mytext.dart';
import 'package:iconify_flutter/icons/mdi.dart';
import 'package:iconify_flutter/icons/ri.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

class Profile extends StatefulWidget {
  final String? toUserId;
  final int? isAd;
  const Profile({super.key, required this.toUserId, required this.isAd});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> with TickerProviderStateMixin {
  late ProfileProvider profileProvider;
  late ChatProvider chatProvider;
  late PageController pageController;
  final ScrollController _scrollController = ScrollController();
  final ScrollController _scrollProfileVideoController = ScrollController();
  final ScrollController _scrollFeedController = ScrollController();
  final ScrollController _scrollSubController = ScrollController();
  late Future<List<ConversionModel>> _conversationFuture;
  final ArtistStatusRepository _artistStatusRepository =
      ArtistStatusRepository();
  bool _artistStatusLoading = false;
  ArtistStatus _artistStatus = ArtistStatus.notApplied();

  bool get _artistApproved => _artistStatus.isApproved;

  String get _artistButtonLabel {
    if (_artistStatusLoading) return 'Checking artist status...';
    if (_artistApproved) return 'Artist Dashboard';
    if (!_artistStatus.hasApplied ||
        _artistStatus.applicationStatus == 'not_applied') {
      return 'Become Artist';
    }
    switch (_artistStatus.applicationStatus) {
      case 'pending':
        return 'Artist Application Pending';
      case 'rejected':
        return 'Artist Application Rejected';
      case 'suspended':
        return 'Artist Account Suspended';
      default:
        return 'View Artist Application';
    }
  }

  @override
  void initState() {
    super.initState();
    profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    chatProvider = Provider.of<ChatProvider>(context, listen: false);
    pageController = PageController(initialPage: 0);
    _scrollController.addListener(_scrollListener);
    _scrollProfileVideoController.addListener(_scrollProfileVideoListener);
    _scrollFeedController.addListener(_scrollFeedListener);
    _scrollSubController.addListener(_scrollSubListener);
    profileProvider.position = 0;
    _loadProfileData();
    if (widget.toUserId == Constant.userID) _loadArtistStatus();
  }

  Future<void> _loadArtistStatus() async {
    final userId = Constant.userID;
    if (userId == null || userId.toString().isEmpty) return;
    if (mounted) setState(() => _artistStatusLoading = true);
    try {
      final status = await _artistStatusRepository.fetchForUser(
        userId.toString(),
      );
      if (!mounted) return;
      setState(() => _artistStatus = status);
    } catch (_) {
      // Keep the profile usable when the artist-status endpoint is unavailable.
    } finally {
      if (mounted) setState(() => _artistStatusLoading = false);
    }
  }

  Future<void> _openArtistDestination() async {
    if (_artistStatusLoading) return;
    Utils.navigatePage(
      context,
      _artistApproved
          ? const ArtistDashboardPage()
          : const ArtistApplicationPage(),
      '2',
    );
    await _loadArtistStatus();
  }

  Future<void> _loadProfileData() async {
    profileProvider.clearContent();
    Future.wait([
      getData(),
      profileProvider.getUserHighlightContent(widget.toUserId ?? ""),
      _fetchSuggestion(),
      getApi(),
    ]);
  }

  Future<void> getData() async {
    final fo = Provider.of<FollowUnfollowProvider>(context, listen: false);
    await profileProvider.getprofile(context, widget.toUserId ?? "");

    final result =
        (profileProvider.profileModel.status == 200 &&
            (profileProvider.profileModel.result?.length ?? 0) > 0)
        ? (profileProvider.profileModel.result?[0])
        : null;
    fo.setInitialData(
      channelId: widget.toUserId.toString(),
      isFollow: result?.isFollow == 1,
      followers: result?.followers ?? 0,
      isChannel: true,
    );
  }

  Future<void> getApi() async {
    if (widget.isAd == 0) {
      fetchReel(0);
    } else {
      fetchAds(0);
    }
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (profileProvider.currentPage ?? 0) < (profileProvider.totalPage ?? 0)) {
      profileProvider.setLoadMore(true);
      if (widget.isAd == 0) {
        fetchReel(profileProvider.currentPage ?? 0);
      } else {
        fetchAds(profileProvider.currentPage);
      }
    }
  }

  void _scrollProfileVideoListener() {
    if (!_scrollProfileVideoController.hasClients) return;
    if (_scrollProfileVideoController.offset >=
            _scrollProfileVideoController.position.maxScrollExtent - 300 &&
        !_scrollProfileVideoController.position.outOfRange &&
        (profileProvider.currentVideoPage ?? 0) <
            (profileProvider.totalVideoPage ?? 0)) {
      profileProvider.setVideoLoadMore(true);
      fetchProfileVideos(profileProvider.currentVideoPage);
    }
  }

  void _scrollFeedListener() {
    if (!_scrollFeedController.hasClients) return;
    if (_scrollFeedController.offset >=
            _scrollFeedController.position.maxScrollExtent &&
        !_scrollFeedController.position.outOfRange &&
        (profileProvider.currentFeedPage ?? 0) <
            (profileProvider.totalFeedPage ?? 0)) {
      profileProvider.setFeedLoadMore(true);
      fetchFeed(profileProvider.currentFeedPage ?? 0);
    }
  }

  void _scrollSubListener() {
    if (!_scrollSubController.hasClients) return;
    if (_scrollSubController.offset >=
            _scrollSubController.position.maxScrollExtent &&
        !_scrollSubController.position.outOfRange) {
      if (profileProvider.subscriptionTabType == "reel") {
        if ((profileProvider.currentPage ?? 0) <
            (profileProvider.totalPage ?? 0)) {
          profileProvider.setLoadMore(true);
          fetchSubscriptionReel(profileProvider.currentPage ?? 0);
        }
      } else {
        if ((profileProvider.currentFeedPage ?? 0) <
            (profileProvider.totalFeedPage ?? 0)) {
          profileProvider.setFeedLoadMore(true);
          fetchSubscriptionFeed(profileProvider.currentFeedPage ?? 0);
        }
      }
    }
  }

  Future<void> fetchSubscriptionReel(int? nextPage) async {
    await profileProvider.getSubscriptionReel(
      widget.toUserId,
      (nextPage ?? 0) + 1,
    );
  }

  Future<void> fetchSubscriptionFeed(int? nextPage) async {
    await profileProvider.getSubscriptionFeed(
      widget.toUserId,
      (nextPage ?? 0) + 1,
    );
  }

  Future<void> fetchFeed(int? nextPage) async {
    await profileProvider.getFeed(widget.toUserId, (nextPage ?? 0) + 1);
  }

  Future<void> fetchProfileVideos(int? nextPage) async {
    await profileProvider.getUserVideos(
      widget.toUserId ?? '',
      (nextPage ?? 0) + 1,
    );
  }

  Future<void> fetchReel(int? nextPage) async {
    await profileProvider.getReel(widget.toUserId, (nextPage ?? 0) + 1);
  }

  Future<void> fetchAds(int? nextPage) async {
    await profileProvider.getUserAdsContent(
      widget.toUserId,
      (nextPage ?? 0) + 1,
    );
  }

  Future<void> _fetchSuggestion() async {
    if (profileProvider.profileModel.status == 200 &&
        (profileProvider.profileModel.result?.length ?? 0) > 0) {
      final bool isPrivate =
          profileProvider.profileModel.result?[0].isPrivate == 1;
      final bool isFollow =
          profileProvider.profileModel.result?[0].isFollow == 1;

      // show full buttons when
      final bool showAllButtons =
          (Constant.userID == widget.toUserId) || (!isPrivate || isFollow);
      if (!showAllButtons) {
        await profileProvider.getSuggestion(0);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollFeedController.removeListener(_scrollFeedListener);
    _scrollProfileVideoController.removeListener(_scrollProfileVideoListener);
    _scrollSubController.removeListener(_scrollSubListener);
    _scrollController.dispose();
    _scrollFeedController.dispose();
    _scrollProfileVideoController.dispose();
    _scrollSubController.dispose();
    pageController.dispose();
    // profileProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      body: Consumer<ProfileProvider>(
        builder: (context, profileProvider, child) {
          final model =
              (profileProvider.profileModel.status == 200 &&
                  (profileProvider.profileModel.result?.length ?? 0) > 0)
              ? profileProvider.profileModel.result!.first
              : null;
          final isEligible = model?.isEligible == 1;
          final isSubscription = model?.isSubscription == 1;
          final isSubscribed = model?.isSubscribed == 1;
          final showContentTab =
              isEligible && !(isSubscription == false && isSubscribed == false);

          return DefaultTabController(
            length: showContentTab ? 4 : 3,
            child: RefreshIndicator(
              backgroundColor: appbgcolor,
              color: colorPrimary,
              triggerMode: RefreshIndicatorTriggerMode.anywhere,
              onRefresh: () async {
                profileProvider.clearProvider();
                await _loadProfileData();
              },
              child: _buildMainData(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainData() {
    final model = (profileProvider.profileModel.result?.length ?? 0) > 0
        ? (profileProvider.profileModel.result?[0])
        : null;
    final bool isPrivate = model?.isPrivate == 1;
    final bool isBlock = model?.isBlock == 1;
    final bool isFollow = model?.isFollow == 1;
    final bool isOwnProfile = Constant.userID == widget.toUserId;
    final isEligible = model?.isEligible == 1;
    final isSubscription = model?.isSubscription == 1;
    final isSubscribed = model?.isSubscribed == 1;
    final bool showContentTab =
        isEligible && !(isSubscription == false && isSubscribed == false);

    // 🔒 BLOCK HAS HIGHEST PRIORITY

    // show full buttons when

    final bool showAllButtons = isOwnProfile || (!isPrivate || isFollow);

    final ScrollController activeController;
    if (showContentTab) {
      activeController = profileProvider.position == 0
          ? _scrollController
          : profileProvider.position == 1
          ? _scrollSubController
          : profileProvider.position == 2
          ? _scrollFeedController
          : _scrollProfileVideoController;
    } else {
      activeController = profileProvider.position == 0
          ? _scrollController
          : profileProvider.position == 1
          ? _scrollFeedController
          : _scrollProfileVideoController;
    }

    return NestedScrollView(
      controller: activeController,
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          /// ✅ Instagram-like AppBar
          _appBar(),

          /// ✅ Profile Header (Scrollable)
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: .start,
              mainAxisAlignment: .start,
              children: [
                buildProfile(),
                Center(child: Utils.showBannerAd(context)),
                SizedBox(height: 10),
              ],
            ),
          ),

          /// ✅ Tabs pinned like Instagram
          if (showAllButtons && widget.isAd == 0)
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabHeaderDelegate(height: 35, child: _buildTab()),
            ),
        ];
      },
      body: SafeArea(
        top: false,
        child: (isBlock && !isOwnProfile)
            ? Center(child: _blockedText())
            : (showAllButtons)
            ? widget.isAd == 1
                  ? buildAds()
                  : buildPageView()
            : Column(
                crossAxisAlignment: .start,
                mainAxisAlignment: .start,
                spacing: 10,
                children: [_myPrivateText(), suggestedUserList()],
              ),
      ),
    );
  }

  Widget _blockedText() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: MyText(
        text: "You have blocked this user.\nUnblock to view profile.",
        color: white,
        fontsizeNormal: Dimens.textBig,
        fontstyle: FontStyle.normal,
        fontwaight: FontWeight.w500,
        textalign: TextAlign.center,
      ),
    );
  }

  Widget _appBar() {
    final profile =
        (profileProvider.profileModel.status == 200 &&
            (profileProvider.profileModel.result?.isNotEmpty ?? false))
        ? profileProvider.profileModel.result?.first
        : null;
    final isOwnProfile = widget.toUserId == Constant.userID;

    return ProfileAppBar(
      isOwnProfile: isOwnProfile,
      canPop: Navigator.canPop(context),
      userName: profile?.userName ?? '',
      isVerified:
          Constant.isVerified == '1' && profile?.isVerified.toString() == '1',
      onBack: () {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      },
      onOpenSettings: () {
        Utils.navigatePage(context, Setting(), '2');
      },
      onOpenQrCode: () {
        Utils.navigatePage(
          context,
          MyQrCode(
            userId: widget.toUserId,
            userName: profile?.userName?.toString() ?? 'Guest User',
          ),
          '2',
        );
      },
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(2)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(2)}K';
    return count.toString();
  }

  Widget buildProfile() {
    if (profileProvider.profileloading) {
      return buildProfileShimmer();
    } else {
      if (profileProvider.profileModel.status == 200 &&
          profileProvider.profileModel.result != null) {
        final profileList = profileProvider.profileModel.result?[0];
        final bool isPrivate = profileList?.isPrivate == 1;
        final bool isFollow = profileList?.isFollow == 1;


        // show full buttons when
        final bool showAllButtons =
            (Constant.userID == widget.toUserId) || (!isPrivate || isFollow);

        return Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: Column(
            mainAxisAlignment: .center,
            crossAxisAlignment: .start,
            children: [
              /* Profile image and total likes, follow and followin count show */
              Row(
                crossAxisAlignment: .center,
                mainAxisAlignment: .start,
                spacing: 30,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      kIsWeb
                          ? MyNetworkImage(
                              radius: 200,
                              height: 80,
                              width: 80,
                              imagePath:
                                  (profileProvider.profileModel.status == 200 &&
                                      profileProvider.profileModel.result !=
                                          null)
                                  ? (profileList?.image.toString() ?? "")
                                  : "",
                              fit: BoxFit.cover,
                            )
                          : Utils.gradientBorder(
                              radius: 200,
                              height: 80,
                              width: 80,
                              thickness: 4,
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: MyNetworkImage(
                                  radius: 200,
                                  height: 80,
                                  width: 80,
                                  imagePath:
                                      (profileProvider.profileModel.status ==
                                              200 &&
                                          profileProvider.profileModel.result !=
                                              null)
                                      ? (profileList?.image.toString() ?? "")
                                      : "",
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                      // if (widget.toUserId == Constant.userID)
                      //   Positioned(top: -12, child: noteBubbleWithTail()),
                      if (widget.toUserId == Constant.userID)
                        Positioned(
                          bottom: 3,
                          right: 3,
                          child: InkWell(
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
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: white,
                                border: Border.all(
                                  width: 3,
                                  color: appbgcolor,
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: const Icon(
                                Icons.add,
                                size: 14,
                                color: black,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      mainAxisAlignment: .start,
                      spacing: 10,
                      children: [
                        MyText(
                          color: white,
                          text:
                              profileList?.fullName == "" &&
                                  (profileProvider
                                              .profileModel
                                              .result?[0]
                                              .fullName ??
                                          "")
                                      .isEmpty
                              ? (profileList?.userName.toString().trim() ?? "")
                              : profileList?.fullName.toString().trim() ?? "",
                          multilanguage: false,
                          textalign: TextAlign.center,
                          fontsizeNormal: Dimens.textMedium,
                          maxline: 1,
                          fontwaight: FontWeight.w400,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                        Row(
                          mainAxisAlignment: .spaceBetween,
                          crossAxisAlignment: .center,
                          spacing: 12,
                          children: [
                            ProfileStatItem(
                              onTap: () {},
                              count: _formatCount(
                                profileList?.totalLikeCount ?? 0,
                              ),
                              name: "likes",
                            ),
                            Consumer<FollowUnfollowProvider>(
                              builder:
                                  (context, followUnfollowProvider, child) {
                                    return ProfileStatItem(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => FollowFollowingList(
                                              tabIndex: 0,
                                              type: "followers",
                                              userId: widget.toUserId,
                                              fullName:
                                                  profileList?.fullName
                                                      .toString() ??
                                                  "",
                                              profileImage:
                                                  profileList?.image
                                                      .toString() ??
                                                  "",
                                              name: profileList?.userName ?? "",
                                            ),
                                          ),
                                        ).then((_) async {
                                          await _loadProfileData();
                                        });
                                      },
                                      count: Utils.kmbGenerator(
                                        followUnfollowProvider.followers(
                                          widget.toUserId ?? "",
                                        ),
                                      ),
                                      name: "followers",
                                    );
                                  },
                            ),
                            ProfileStatItem(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => FollowFollowingList(
                                      tabIndex: 1,
                                      type: "following",
                                      userId: widget.toUserId,
                                      fullName:
                                          profileList?.fullName.toString() ??
                                          "",
                                      profileImage:
                                          profileList?.image.toString() ?? "",
                                      name: profileList?.userName ?? "",
                                    ),
                                  ),
                                ).then((_) async {
                                  await _loadProfileData();
                                });
                              },
                              count: (profileList?.following ?? 0).toString(),
                              name: "following",
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              /* Description */
              SizedBox(height: 10),
              /* Row(
                crossAxisAlignment: .center,
                mainAxisAlignment: .start,
                spacing: 14,
                children: [ */
              if ((profileList?.description ?? "").isNotEmpty)
                ExpandableText(
                  expandOnTextTap: true,
                  collapseOnTextTap: true,
                  linkStyle: GoogleFonts.inter(
                    fontSize: Dimens.textMedium,
                    fontStyle: FontStyle.normal,
                    color: gray,
                    fontWeight: FontWeight.w500,
                  ),
                  style: GoogleFonts.inter(
                    fontSize: Dimens.textMedium,
                    fontStyle: FontStyle.normal,
                    color: white,
                    fontWeight: FontWeight.w400,
                  ),
                  profileList?.description ?? "",
                  expandText: 'More',
                  collapseText: "Less",
                  linkColor: colorPrimary,
                  maxLines: 4,
                ),
              /*  InkWell(
                    splashColor: transparent,
                    focusColor: transparent,
                    highlightColor: transparent,
                    hoverColor: transparent,
                    onTap: () {
                      Utils.navigatePage(context, Levels(), "2");
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: colorPrimary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: MyText(
                        color: white,
                        text: "LVL",
                        multilanguage: false,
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
              ), */

              /* Fireds follows list */
              if ((widget.toUserId != Constant.userID)) SizedBox(height: 10),
              /* Pending */
              if ((widget.toUserId != Constant.userID))
                Utils.userFriendsImage(
                  image: profileList?.friendsImage ?? "",
                  followerCount: profileList?.otherFollowers ?? 0,
                ),
              const SizedBox(height: 20),
              (widget.toUserId == Constant.userID)
                  /* Login User profile show */
                  ? Column(
                      children: [
                        Row(
                          spacing: 10,
                          children: [
                            Expanded(
                              child: ProfilePrimaryButton(
                                label: 'editprofile',
                                backgroundColor: colorPrimary,
                                onTap: () {
                                  Utils.navigatePage(context, UpdateProfile(), '2');
                                },
                              ),
                            ),
                            Expanded(
                              child: ProfileActionButton(
                                label: 'Creator Studio',
                                icon: Icons.dashboard_customize_rounded,
                                onTap: () {
                                  Utils.navigatePage(
                                    context,
                                    const CreatorStudioHomePage(),
                                    '2',
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          spacing: 10,
                          children: [
                            Expanded(
                              child: ProfileActionButton(
                                label: 'Achievements',
                                icon: Icons.workspace_premium_rounded,
                                onTap: () {
                                  Utils.navigatePage(context, const AchievementsPage(), '2');
                                },
                              ),
                            ),
                            Expanded(
                              child: ProfileActionButton(
                                label: _artistButtonLabel,
                                icon: _artistApproved
                                    ? Icons.dashboard_customize_rounded
                                    : Icons.person_add_alt_1_rounded,
                                onTap: _openArtistDestination,
                              ),
                            ),
                            if ((profileList?.isVerified ?? 0) != 1)
                              Expanded(
                                child: ProfileActionButton(
                                  label: 'Request Blue Tick',
                                  icon: Icons.verified_rounded,
                                  onTap: () {
                                    Utils.navigatePage(
                                      context,
                                      const PaidVerificationPage(),
                                      '2',
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ],
                    )
                  /* unther user profile show */
                  : showAllButtons
                  ? Row(
                      crossAxisAlignment: .start,
                      spacing: 10,
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Expanded(
                          child: FollowUnfollowButton(
                            channelType: true,
                            channelId: widget.toUserId,
                            dataList: profileList,
                            followers: profileList?.followers ?? 0,
                            isFollow: profileList?.isFollow ?? 0,
                            uiType: "profile",
                          ),
                        ),
                        if (widget.isAd == 0)
                          Expanded(
                            child: sendRequestChat(
                              toUserId:
                                  profileList?.firebaseId.toString() ?? "",
                            ),
                          ),
                        ProfilePrimaryButton(
                          backgroundColor: blackFeed,
                          onTap: () async {
                            if (Utils.checkLoginUser(context)) {
                              showBlockUserDialog();
                            }
                          },
                          icon: Icons.block,
                        ),
                      ],
                    )
                  : FollowUnfollowButton(
                      channelType: true,
                      channelId: widget.toUserId,
                      dataList: profileList,
                      followers: profileList?.followers ?? 0,
                      isFollow: profileList?.isFollow ?? 0,
                      uiType: "profile",
                    ),
            ],
          ),
        );
      } else {
        return NoData();
      }
    }
  }

  /* Creator subscriptions were removed from this build. */
  void _showSubscriptionOfferSheet(dynamic profileData) {}

  /* Block Dialog */
  void showBlockUserDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: MyText(
          color: black,
          text: "block_user",
          multilanguage: true,
          textalign: TextAlign.center,
          fontsizeNormal: Dimens.textBig,
          maxline: 1,
          fontwaight: FontWeight.w600,
          overflow: TextOverflow.ellipsis,
          fontstyle: FontStyle.normal,
        ),
        content: MyText(
          color: black,
          text: "block_user_desc",
          multilanguage: true,
          textalign: TextAlign.justify,
          fontsizeNormal: Dimens.textMedium,
          maxline: 4,
          fontwaight: FontWeight.w400,
          overflow: TextOverflow.ellipsis,
          fontstyle: FontStyle.normal,
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 8),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: MyText(
              color: black,
              text: "cancel",
              multilanguage: true,
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textTitle,
              maxline: 1,
              fontwaight: FontWeight.w400,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (Utils.checkLoginUser(context)) {
                await profileProvider.getAddUnBlockUser(widget.toUserId ?? "");
              }
            },
            child: MyText(
              color: colorPrimary,
              text: "block",
              multilanguage: true,
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textTitle,
              maxline: 1,
              fontwaight: FontWeight.w600,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ),
        ],
      ),
    );
  }

  /* Private Account Test */
  Widget _myPrivateText() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 60, 10, 20),
      child: Row(
        crossAxisAlignment: .center,
        mainAxisAlignment: .start,
        spacing: 20,
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: transparent,
              border: Border.all(
                width: 1,
                color: gray.withValues(alpha: 0.4),
                style: BorderStyle.solid,
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lock, size: 20, color: white),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: .start,
              spacing: 4,
              children: [
                MyText(
                  color: gray,
                  text: "this_private",
                  textalign: TextAlign.left,
                  fontsizeNormal: Dimens.textMedium,
                  multilanguage: true,
                  maxline: 1,
                  fontwaight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
                MyText(
                  color: gray,
                  text: "pricate_desc",
                  textalign: TextAlign.left,
                  fontsizeNormal: Dimens.textMedium,
                  multilanguage: true,
                  maxline: 2,
                  fontwaight: FontWeight.w400,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget suggestedUserList() {
    if (profileProvider.loadingSuggestion) {
      return Utils.pageLoader(context);
    } else {
      if (profileProvider.userListModel.status == 200 &&
          (profileProvider.userListModel.result?.length ?? 0) > 0) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
          child: Column(
            crossAxisAlignment: .start,
            mainAxisAlignment: .start,
            spacing: 10,
            children: [
              Row(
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
              SingleChildScrollView(
                padding: EdgeInsets.zero,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .start,
                  spacing: 10,
                  children: List.generate(
                    profileProvider.userListModel.result?.length ?? 0,
                    (index) {
                      final suggestionList =
                          profileProvider.userListModel.result?[index];
                      return Stack(
                        children: [
                          AnimatedContainer(
                            width: 150,
                            padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                            duration: Duration(milliseconds: 600),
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
                                SizedBox(height: 10),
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
                                InkWell(
                                  focusColor: transparent,
                                  splashColor: transparent,
                                  highlightColor: transparent,
                                  hoverColor: transparent,
                                  onTap: () async {
                                    if (Utils.checkLoginUser(context)) {
                                      await profileProvider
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
                                  await profileProvider.getRemoveUser(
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

  /* Message and request button show code */
  Widget sendRequestChat({required String? toUserId}) {
    final userList = profileProvider.profileModel.result?[0];

    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        if (toUserId == Constant.firebaseId) {
          return SizedBox();
        }

        return StreamBuilder<ChatRequestModel?>(
          stream: chatProvider.getChatRequestBetween(
            Constant.firebaseId ?? "",
            toUserId ?? "",
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Utils.pageLoader(context);
            }

            final myRequest = snapshot.data;

            // 1️⃣ No Request Exists → Show REQUEST BUTTON
            if (myRequest == null) {
              return _btn(
                onTap: () async {
                  if (Utils.checkLoginUser(context)) {
                    if (toUserId != "" && (toUserId ?? "").isNotEmpty) {
                      await _sendRequest(toUserId);
                    }
                  }
                },
                title: "request",
              );
            }

            final status = myRequest.status ?? -1;

            printLog("Request Status: $status");
            printLog("Request SenderId: ${myRequest.senderId}");
            printLog("CurrentUser: ${Constant.firebaseId}");

            // 2️⃣ STATUS = ACCEPTED → Show MESSAGE button
            if (status == 2) {
              return _btn(
                onTap: () {
                  if (Utils.checkLoginUser(context)) {
                    final name = (userList?.fullName?.isEmpty ?? true)
                        ? (userList?.userName ?? "")
                        : (userList?.fullName ?? "");

                    Utils.navigatePage(
                      context,
                      Message(
                        bioData: userList?.description ?? "",
                        profileImg: userList?.image ?? "",
                        toChatId: toUserId,
                        toUserName: name,
                        number: userList?.mobileNumber ?? "",
                      ),
                      "2",
                    );
                  }
                },
                title: "message",
              );
            }

            // 3️⃣ STATUS = PENDING → Check who sent it
            if (status == 0) {
              // YOU sent request → show WAIT button
              if (myRequest.senderId == Constant.firebaseId) {
                return _btn(
                  onTap: () {
                    Utils.displaySuccessMotionToast(
                      context,
                      "error",
                      "Request pending. Please wait.",
                      false,
                    );
                  },
                  title: "wait",
                );
              }

              // Other user sent request to YOU → show ACCEPT BUTTON
              return _btn(
                onTap: () async {
                  await chatProvider.updateChatRequestStatus(
                    fromUserId: myRequest.senderId ?? "",
                    toUserId: myRequest.receiverId ?? "",
                    status: FirestoreConstants.statusAccepted, // ACCEPT
                  );
                },
                title: "accept",
              );
            }

            // 4️⃣ STATUS = REJECTED → Show REQUEST AGAIN
            if (status == 3) {
              return _btn(
                onTap: () async {
                  if (Utils.checkLoginUser(context)) {
                    if (toUserId == "" && (toUserId ?? "").isNotEmpty) {
                      await _sendRequest(toUserId);
                    }
                  }
                },
                title: "request",
              );
            }

            // DEFAULT (no change)
            return SizedBox();
          },
        );
      },
    );
  }

  Future<void> _sendRequest(String? toUSerId) async {
    if (toUSerId == Constant.firebaseId) {
      Utils.displaySuccessMotionToast(
        context,
        "error",
        "You can't request yourself!",
        false,
      );

      return;
    }

    await chatProvider.sendChatRequest(
      fromUserId: Constant.firebaseId ?? "",
      toUserId: toUSerId ?? "",
      name: Constant.fullName ?? "",
      useremail: Constant.email ?? "",
      userimage: Constant.userImage ?? "",
      username: Constant.channelName ?? "",
    );
  }

  Widget _btn({required VoidCallback onTap, String? title}) {
    return InkWell(
      focusColor: transparent,
      splashColor: transparent,
      highlightColor: transparent,
      hoverColor: transparent,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: black,
          borderRadius: BorderRadius.circular(10),
        ),
        child: MyText(
          color: white,
          multilanguage: true,
          text: title ?? "",
          textalign: TextAlign.center,
          fontsizeNormal: Dimens.textTitle,
          maxline: 1,
          fontwaight: FontWeight.w400,
          overflow: TextOverflow.ellipsis,
          fontstyle: FontStyle.normal,
        ),
      ),
    );
  }

  /* Publish Data show in Bottom sheet */

  void publishBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: lightBlack,
      showDragHandle: true,
      sheetAnimationStyle: AnimationStyle(
        curve: Curves.bounceOut,
        duration: Duration(milliseconds: 400),
      ),
      isDismissible: true,
      isScrollControlled: true,
      enableDrag: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
          width: MediaQuery.sizeOf(context).width,
          child: Wrap(
            spacing: 20,
            runSpacing: 20,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                highlightColor: transparent,
                onTap: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                  if (Utils.checkLoginUser(context)) {
                    Utils.navigatePage(
                      context,
                      GalleryImageVideo(uploadType: "feed"),
                      "2",
                    );
                  }
                },
                child: Row(
                  spacing: 20,
                  crossAxisAlignment: .center,
                  mainAxisAlignment: .start,
                  children: [
                    const Icon(Icons.feed, size: 20, color: white),
                    MyText(
                      color: white,
                      multilanguage: true,
                      text: "feeds",
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textTitle,
                      maxline: 1,
                      fontwaight: FontWeight.w500,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                  ],
                ),
              ),
              Divider(thickness: 1, color: black),
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                highlightColor: transparent,
                onTap: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                  if (Utils.checkLoginUser(context)) {
                    Utils.navigatePage(
                      context,
                      GalleryImageVideo(uploadType: "story"),
                      "2",
                    );
                  }
                },
                child: Row(
                  spacing: 20,
                  crossAxisAlignment: .center,
                  mainAxisAlignment: .start,
                  children: [
                    Icon(
                      Icons.play_circle_outline_sharp,
                      size: 20,
                      color: white,
                    ),
                    MyText(
                      color: white,
                      multilanguage: true,
                      text: "story",
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textTitle,
                      maxline: 1,
                      fontwaight: FontWeight.w500,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                  ],
                ),
              ),
              Divider(thickness: 1, color: black),
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                highlightColor: transparent,
                onTap: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                  if (Utils.checkLoginUser(context)) {
                    Utils.navigatePage(
                      context,
                      GalleryImageVideo(uploadType: "reel"),
                      "2",
                    );
                  }
                },
                child: Row(
                  spacing: 20,
                  crossAxisAlignment: .center,
                  mainAxisAlignment: .start,
                  children: [
                    const Icon(
                      Icons.subscriptions_rounded,
                      size: 20,
                      color: white,
                    ),
                    MyText(
                      color: white,
                      multilanguage: true,
                      text: "reels",
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textTitle,
                      maxline: 1,
                      fontwaight: FontWeight.w500,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                  ],
                ),
              ),
              Divider(thickness: 1, color: black),
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                highlightColor: transparent,
                onTap: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                  Utils.jumpToMultiLive(
                    context: context,
                    isFake: Constant.isFake ?? "",
                    isHost: true,
                    userId: Constant.userID ?? "",
                    userName:
                        profileProvider.profileModel.result?[0].userName ?? "",
                    name:
                        profileProvider.profileModel.result?[0].fullName ?? "",
                    userImage:
                        profileProvider.profileModel.result?[0].image ?? "",
                  );
                },
                child: Row(
                  spacing: 20,
                  crossAxisAlignment: .center,
                  mainAxisAlignment: .start,
                  children: [
                    const Icon(Icons.live_tv_rounded, size: 20, color: white),
                    MyText(
                      color: white,
                      multilanguage: true,
                      text: "go_live",
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textTitle,
                      maxline: 1,
                      fontwaight: FontWeight.w500,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                  ],
                ),
              ),
              Divider(thickness: 1, color: black),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget buildProfileShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
      child: Column(
        mainAxisAlignment: .center,
        crossAxisAlignment: .start,
        children: [
          /* Profile image and total likes, follow and followin count show */
          Row(
            crossAxisAlignment: .center,
            mainAxisAlignment: .start,
            spacing: 20,
            children: [
              Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(
                  border: Border.all(
                    width: 1,
                    style: BorderStyle.solid,
                    color: white,
                  ),
                  shape: BoxShape.circle,
                ),
                child: CustomWidget.circular(height: 80, width: 80),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: .spaceAround,
                  crossAxisAlignment: .center,
                  spacing: 20,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          CustomWidget.roundcorner(height: 5, width: 60),
                          MyText(
                            color: white,
                            text: "likes",
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textMedium,
                            maxline: 1,
                            multilanguage: true,
                            fontwaight: FontWeight.w500,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 30, color: white),
                    Expanded(
                      child: Column(
                        children: [
                          CustomWidget.roundcorner(height: 5, width: 60),
                          MyText(
                            color: white,
                            text: "follow",
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textMedium,
                            multilanguage: true,
                            maxline: 1,
                            fontwaight: FontWeight.w500,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 30, color: white),
                    Expanded(
                      child: Column(
                        children: [
                          CustomWidget.roundcorner(height: 5, width: 60),
                          MyText(
                            color: white,
                            text: "following",
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textMedium,
                            multilanguage: true,
                            maxline: 1,
                            fontwaight: FontWeight.w500,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          /* User  name  */
          Row(
            crossAxisAlignment: .start,
            spacing: 10,
            mainAxisAlignment: .start,
            children: [
              Flexible(
                fit: FlexFit.loose,
                child: CustomWidget.roundcorner(height: 10, width: 200),
              ),
              Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
                decoration: BoxDecoration(
                  color: colorPrimary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CustomWidget.roundcorner(height: 5, width: 30),
              ),
            ],
          ),
          /* Description */
          SizedBox(height: 10),
          CustomWidget.roundcorner(
            height: 5,
            width: MediaQuery.sizeOf(context).width,
          ),
          CustomWidget.roundcorner(
            height: 5,
            width: MediaQuery.sizeOf(context).width,
          ),
          CustomWidget.roundcorner(
            height: 5,
            width: MediaQuery.sizeOf(context).width,
          ),
          CustomWidget.roundcorner(
            height: 5,
            width: MediaQuery.sizeOf(context).width * 0.8,
          ),
          const SizedBox(height: 20),
          (widget.toUserId == Constant.userID)
              /* Login User profile show */
              ? _buildButton(
                  btn1: "setting",
                  onTap1: () {},
                  btn2: "publish",
                  iconData: Icons.person_add,
                )
              /* unther user profile show */
              : _buildButton(
                  btn1: "follow",
                  onTap1: () {},
                  btn2: "message",
                  iconData: Icons.more_horiz,
                ),
        ],
      ),
    );
  }

  Widget _buildButton({
    VoidCallback? onTap1,
    onTap2,
    onTap3,
    String? btn1,
    btn2,
    IconData? iconData,
  }) {
    return Row(
      crossAxisAlignment: .start,
      spacing: 14,
      mainAxisAlignment: .spaceBetween,
      children: [
        Expanded(
          child: InkWell(
            focusColor: transparent,
            splashColor: transparent,
            highlightColor: transparent,
            hoverColor: transparent,
            onTap: onTap1,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: blackFeed,
                borderRadius: BorderRadius.circular(10),
              ),
              child: MyText(
                color: white,
                multilanguage: true,
                text: btn1 ?? "",
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textTitle,
                maxline: 1,
                fontwaight: FontWeight.w400,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ),
          ),
        ),
        Expanded(
          child: InkWell(
            focusColor: transparent,
            splashColor: transparent,
            highlightColor: transparent,
            hoverColor: transparent,
            onTap: onTap2,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: blackFeed,
                borderRadius: BorderRadius.circular(10),
              ),
              child: MyText(
                color: white,
                multilanguage: true,
                text: btn2 ?? "",
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textTitle,
                maxline: 1,
                fontwaight: FontWeight.w400,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ),
          ),
        ),
        InkWell(
          focusColor: transparent,
          splashColor: transparent,
          highlightColor: transparent,
          hoverColor: transparent,
          onTap: onTap3,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: blackFeed,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(iconData, size: 20, color: white),
          ),
        ),
      ],
    );
  }


  Widget buildHighlightData() {
    if (profileProvider.highlightLoading) {
      return _buildHighlightShimmer();
    } else {
      if (profileProvider.userHighlightContentModel.status == 200 &&
          (profileProvider.userHighlightContentModel.result?.length ?? 0) > 0) {
        return Row(
          crossAxisAlignment: .start,
          mainAxisAlignment: .start,
          spacing: 10,
          children: List.generate(
            profileProvider.userHighlightContentModel.result?.length ?? 0,
            (index) {
              final userList =
                  profileProvider.userHighlightContentModel.result?[index];
              return SizedBox(
                width: 70,
                child: InkWell(
                  onTap: () {
                    if (Utils.checkLoginUser(context)) {
                      Utils.navigatePage(
                        context,
                        StoryViewPage(
                          typeStory: "profile",
                          userId: widget.toUserId ?? "",
                          contentList:
                              profileProvider
                                  .userHighlightContentModel
                                  .result ??
                              [],
                          storyIndex: index,
                        ),
                        "2",
                      );
                    }
                  },
                  child: Column(
                    crossAxisAlignment: .center,
                    mainAxisAlignment: .start,
                    spacing: 2,
                    children: [
                      AnimatedContainer(
                        duration: Duration(milliseconds: 500),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            width: 3,
                            color: gray,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: MyNetworkImage(
                          height: 44,
                          width: 44,
                          radius: 200,
                          fit: BoxFit.cover,
                          imagePath: ((userList?.contentData?.length ?? 0) > 0)
                              ? (userList?.contentData?[0].image ?? "")
                              : "",
                        ),
                      ),
                      MyText(
                        color: white,
                        multilanguage: false,
                        text: userList?.title ?? "",
                        textalign: TextAlign.center,
                        fontsizeNormal: Dimens.textSmall,
                        maxline: 1,
                        fontwaight: FontWeight.w400,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      } else {
        return const SizedBox.shrink();
      }
    }
  }

  Widget _buildHighlightShimmer() {
    return SingleChildScrollView(
      padding: EdgeInsets.zero,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        crossAxisAlignment: .start,
        mainAxisAlignment: .start,
        spacing: 10,
        children: List.generate(10, (index) {
          return SizedBox(
            width: 70,
            child: Column(
              crossAxisAlignment: .center,
              mainAxisAlignment: .start,
              spacing: 2,
              children: [
                AnimatedContainer(
                  duration: Duration(milliseconds: 500),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 3,
                      color: gray,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: CustomWidget.circular(height: 44, width: 44),
                ),
                CustomWidget.rectangular(height: 10, width: 44),
              ],
            ),
          );
        }),
      ),
    );
  }

  /*=========================================== New Tab ===============================================*/
  Widget _buildTab() {
    return Consumer<ProfileProvider>(
      builder: (context, p, child) {
        final model =
            (p.profileModel.status == 200 &&
                (p.profileModel.result?.length ?? 0) > 0)
            ? p.profileModel.result!.first
            : null;
        final isEligible = model?.isEligible == 1;
        final isSubscription = model?.isSubscription == 1;
        final isSubscribed = model?.isSubscribed == 1;
        final showContentTab =
            isEligible && !(isSubscription == false && isSubscribed == false);
        final showContentSubscribeButton =
            isEligible && isSubscription && !isSubscribed;
        final itemCount = showContentTab ? 4 : 3;

        return Container(
          color: appbgcolor,
          width: MediaQuery.of(context).size.width,
          child: Column(
            children: [
              TabBar(
                onTap: (value) {
                  if (profileProvider.position == value) return;
                  profileProvider.changeTab(value);
                  loadTabData(
                    value,
                    showContentTab,
                    showContentSubscribeButton,
                  );
                },
                tabs: List.generate(itemCount, (index) {
                  final icon = showContentTab
                      ? index == 0
                            ? MaterialSymbols.subscriptions_rounded
                            : index == 1
                            ? Ph.crown
                            : index == 2
                            ? MaterialSymbols.feed_outline_rounded
                            : MaterialSymbols.video_library_rounded
                      : index == 0
                      ? MaterialSymbols.subscriptions_rounded
                      : index == 1
                      ? MaterialSymbols.feed_outline_rounded
                      : MaterialSymbols.video_library_rounded;

                  final color = p.position == index ? colorPrimary : white;

                  if (showContentTab && index == 1) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Iconify(Ph.crown, size: 20, color: color),
                        PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          color: colorPrimaryDark,

                          onSelected: (value) {
                            p.changeTab(1);
                            p.clearContent();
                            p.setSubscriptionTabType(value);
                            if (value == 'reel') {
                              p.clearSubContent();
                              fetchSubscriptionReel(0);
                            } else {
                              p.clearSubContent();
                              fetchSubscriptionFeed(0);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem<String>(
                              value: 'reel',
                              child: MyText(
                                text: 'subscription_reel',
                                multilanguage: true,
                                color: p.subscriptionTabType == 'reel'
                                    ? colorPrimary
                                    : white,
                                fontsizeNormal: Dimens.textMedium,
                              ),
                            ),
                            PopupMenuItem<String>(
                              value: 'feed',
                              child: MyText(
                                text: 'subscription_feed',
                                multilanguage: true,
                                color: p.subscriptionTabType == 'feed'
                                    ? colorPrimary
                                    : white,
                                fontsizeNormal: Dimens.textMedium,
                              ),
                            ),
                          ],
                          child: Icon(
                            Icons.arrow_drop_down,
                            size: 18,
                            color: color,
                          ),
                        ),
                      ],
                    );
                  }

                  return Iconify(icon, size: 20, color: color);
                }),
                dividerColor: transparent,
                indicatorColor: transparent,
              ),
              SizedBox(height: 10),
              Container(
                color: colorPrimaryDark,
                height: 1,
                width: MediaQuery.of(context).size.width,
              ),
              AnimatedAlign(
                alignment: Alignment(
                  -1 + (2 / (itemCount - 1)) * p.position,
                  0,
                ),
                duration: const Duration(milliseconds: 300),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  height: 1,
                  width: MediaQuery.sizeOf(context).width / itemCount,
                  color: colorPrimary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /* Tabbar view itam */
  Widget buildPageView() {
    final model =
        (profileProvider.profileModel.status == 200 &&
            (profileProvider.profileModel.result?.length ?? 0) > 0)
        ? (profileProvider.profileModel.result?[0])
        : null;

    final isEligible = model?.isEligible == 1;
    final isSubscription = model?.isSubscription == 1;
    final isSubscribed = model?.isSubscribed == 1;

    bool showContentTab =
        isEligible && !(isSubscription == false && isSubscribed == false);
    /* subscription on  */
    bool showContentSubscribeButton =
        isEligible && isSubscription && !isSubscribed;
    Widget getCurrentPage() {
      if (showContentTab) {
        if (profileProvider.position == 0) {
          return buildVideo();
        } else if (profileProvider.position == 1) {
          return _buildSubscriptionContent();
        } else if (profileProvider.position == 2) {
          return buildFeed();
        } else {
          return _buildProfileVideos();
        }
      } else {
        if (profileProvider.position == 0) {
          return buildVideo();
        } else if (profileProvider.position == 1) {
          return buildFeed();
        } else {
          return _buildProfileVideos();
        }
      }
    }

    int maxIndex = showContentTab ? 3 : 2;

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity! < 0) {
          // Swipe Left
          if (profileProvider.position < maxIndex) {
            int newIndex = profileProvider.position + 1;
            profileProvider.changeTab(newIndex);
            loadTabData(newIndex, showContentTab, showContentSubscribeButton);
          }
        } else if (details.primaryVelocity! > 0) {
          // Swipe Right
          if (profileProvider.position > 0) {
            int newIndex = profileProvider.position - 1;
            profileProvider.changeTab(newIndex);
            loadTabData(newIndex, showContentTab, showContentSubscribeButton);
          }
        }
      },
      child: PageTransitionSwitcher(
        duration: const Duration(milliseconds: 2000),
        transitionBuilder:
            (
              Widget child,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
            ) {
              return SharedAxisTransition(
                animation: animation,
                secondaryAnimation: secondaryAnimation,
                fillColor: transparent,
                transitionType: SharedAxisTransitionType.horizontal,
                child: child,
              );
            },
        child: KeyedSubtree(
          key: ValueKey(profileProvider.position),
          child: getCurrentPage(),
        ),
      ),
    );
  }

  void loadTabData(
    int index,
    bool showContentTab,
    bool showContentSubscribeButton,
  ) {
    profileProvider.clearContent();

    if (showContentTab) {
      switch (index) {
        case 0:
          fetchReel(0);
          break;
        case 1:
          fetchSubscriptionReel(0);
          break;
        case 2:
          fetchFeed(0);
          break;
        case 3:
          fetchProfileVideos(0);
          break;
      }
    } else {
      switch (index) {
        case 0:
          fetchReel(0);
          break;
        case 1:
          fetchFeed(0);
          break;
        case 2:
          fetchProfileVideos(0);
          break;
      }
    }
  }

  /* ======================== Subscription Content ======================== */

  Widget _buildSubscriptionContent() {
    final profileList = profileProvider.profileModel.result?[0];
    final isEligible = profileList?.isEligible == 1;
    final isSubscription = profileList?.isSubscription == 1;
    final isSubscribed = profileList?.isSubscribed == 1;
    bool showContentSubscribeButton =
        isEligible && isSubscription && !isSubscribed;
    if (showContentSubscribeButton) {
      return Center(
        child: Column(
          crossAxisAlignment: .center,
          mainAxisAlignment: .center,
          spacing: 6,
          children: [
            MyText(
              color: white,
              text: "subscribers_only",
              multilanguage: true,
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textlargeBig,
              maxline: 1,
              fontwaight: FontWeight.w600,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
            MyText(
              color: white,
              text:
                  "${Locales.string(context, "exclusive_content")} ${profileList?.userName ?? ""}",
              multilanguage: false,
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textTitle,
              maxline: 3,
              fontwaight: FontWeight.w600,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
            InkWell(
              onTap: () => _showSubscriptionOfferSheet(profileList),
              child: MyText(
                color: colorAccent,
                text: "subscribe",
                multilanguage: true,
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textTitle,
                maxline: 3,
                fontwaight: FontWeight.w600,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ),
          ],
        ),
      );
    }

    if (profileProvider.subscriptionTabType == "reel") {
      return buildVideo();
    } else {
      return buildFeed();
    }
  }

  /* ======================== Subscription Content ======================== */

  /* ======================== Video Widget ======================== */

  Widget buildVideo() {
    if (profileProvider.loading && !profileProvider.loadMore) {
      return videoShimmer();
    } else {
      if (profileProvider.shortList != null &&
          (profileProvider.shortList?.length ?? 0) > 0) {
        return ListView(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            video(),
            const SizedBox(height: 20),
            if (profileProvider.loadMore)
              Container(
                alignment: Alignment.center,
                margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                child: Utils.pageLoader(context),
              )
            else
              const SizedBox.shrink(),
          ],
        );
      } else {
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: NoData(),
        );
      }
    }
  }

  Widget video() {
    return ResponsiveGridList(
      minItemWidth: 120,
      minItemsPerRow: 3,
      maxItemsPerRow: 3,
      horizontalGridMargin: 0,
      horizontalGridSpacing: 2,
      verticalGridSpacing: 0,
      verticalGridMargin: 0,
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
      ),
      children: List.generate(profileProvider.shortList?.length ?? 0, (index) {
        return _buildVideo(index);
      }),
    );
  }

  Widget _buildVideo(int index) {
    final shortList = profileProvider.shortList?[index];
    return InkWell(
      splashColor: transparent,
      focusColor: transparent,
      hoverColor: transparent,
      highlightColor: transparent,
      onTap: () {
        final type = (shortList?.isSubscription ?? 0) == 1
            ? "subscription_reel"
            : "profile_short";
        if ((shortList?.isPublish ?? 0) == 1) {
          Utils.navigatePage(
            context,
            ShortPages(
              initialIndex: index,
              shortType: type,
              userId: widget.toUserId,
            ),
            "2",
          );
        }
      },
      child: Stack(
        children: [
          MyNetworkImage(
            width: MediaQuery.of(context).size.width,
            height: 165,
            fit: BoxFit.cover,
            imagePath: shortList?.portraitImg ?? "",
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
            child: ((shortList?.isPublish ?? 0) == 0)
                ? MyNetworkImage(
                    height: 40,
                    width: 40,
                    fit: BoxFit.cover,
                    imagePath:
                        "https://cdn-icons-png.flaticon.com/512/8361/8361114.png",
                  )
                : Consumer<PlayerProvider>(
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
  /* ======================== Video Widget ======================== */

  /* ================================ Ads ======================================== */
  Widget buildAds() {
    if (profileProvider.loading && !profileProvider.loadMore) {
      return _adsShimmer();
    } else {
      if (profileProvider.userAdsList != null &&
          (profileProvider.userAdsList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            children: [
              adsWidget(),
              const SizedBox(height: 20),
              if (profileProvider.loadMore)
                Container(
                  alignment: Alignment.center,
                  margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                  child: Utils.pageLoader(context),
                )
              else
                const SizedBox.shrink(),
            ],
          ),
        );
      } else {
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: NoData(),
        );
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
      itemCount: profileProvider.userAdsList?.length ?? 0,
      scrollDirection: Axis.vertical,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        final feedData = profileProvider.userAdsList?[index];
        return Column(
          crossAxisAlignment: .start,
          mainAxisAlignment: .start,
          children: [
            /* Upload image show */
            Utils.adsContent(
              index: index,
              context: context,
              feedAdsList: profileProvider.userAdsList,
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
                              contentId: feedData?.id.toString() ?? "",
                              isUserLike: feedData?.isUserLike ?? 0,
                              totalLike: feedData?.totalLike ?? 0,
                            ),
                            Consumer<CommentProvider>(
                              builder: (context, commentProvider, child) {
                                return Utils.iconWithCount(
                                  size: 25,
                                  showText: true,
                                  iconColor: white,
                                  iconPath: Uil.comment_dots,
                                  count: Utils.kmbGenerator(
                                    feedData?.totalComment ?? 0,
                                  ),
                                  onTap: () {
                                    final comProvider =
                                        Provider.of<CommentProvider>(
                                          context,
                                          listen: false,
                                        );

                                    comProvider.clearProvider();

                                    Utils.commentSheet(
                                      contentType: feedData?.isAd == 0
                                          ? "1"
                                          : "2",
                                      context: context,
                                      videoid: feedData?.id.toString() ?? "",
                                      index: index,
                                      commentType: "feed",
                                      shortVideoList:
                                          profileProvider.userAdsList ?? [],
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
                                    feedData?.totalShare ?? 0,
                                  ),
                                  iconPath: Carbon.send_alt,
                                  onTap: () {
                                    if (Utils.checkLoginUser(context)) {
                                      chatProvider.clearProviderShare();
                                      _conversationFuture = chatProvider
                                          .getConversation(
                                            Constant.firebaseId ?? "",
                                          );
                                      final contentURL =
                                          feedData?.contentType == 1
                                          ? (feedData?.image ?? "")
                                          : (feedData?.video ?? "");

                                      final meType = feedData?.contentType == 1
                                          ? (TypeMessage.image)
                                          : (TypeMessage.video);

                                      printLog("Feed index  $index ");
                                      printLog(
                                        "My Image and video data. conentIndsc $index   ${feedData?.contentType}",
                                      );

                                      Utils.showShareModelSheet(
                                        context: context,
                                        conversationFuture: _conversationFuture,
                                        contentId: feedData?.id.toString(),
                                        contentType: "4",
                                        url: contentURL,
                                        messageType: meType,
                                        videoThumb: (feedData?.image ?? ""),
                                        dataIndex: index,
                                        contentList:
                                            profileProvider.userAdsList ?? [],
                                        name: feedData?.userName ?? "",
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
                        isUserLike: feedData?.isBookmark ?? 0,
                        contentId: feedData?.id.toString() ?? "",
                        screenType: "feed",
                        type: "3",
                      ),
                    ],
                  ),
                  /* END */
                  /* Firends image show */
                  Utils.friendsImage(
                    friendsImages: feedData?.friends?.toString() ?? "",
                    friendsLike: feedData?.friendsLike?.toString() ?? "",
                  ),
                  SizedBox(height: 10),
                  MyText(
                    color: white,
                    multilanguage: false,
                    text: feedData?.title.toString() ?? "",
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

  /* ================================ Ads END ======================================== */

  /* ============================== Feed ============================== */

  Widget buildFeed() {
    if (profileProvider.isFeedLoading && !profileProvider.feedLoadMore) {
      return shimmer();
    } else {
      if (profileProvider.feedList != null &&
          (profileProvider.feedList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            children: [
              feedItem(),
              const SizedBox(height: 20),
              if (profileProvider.feedLoadMore)
                Container(
                  alignment: Alignment.center,
                  margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                  child: Utils.pageLoader(context),
                )
              else
                const SizedBox.shrink(),
            ],
          ),
        );
      } else {
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: NoData(),
        );
      }
    }
  }

  Widget feedItem() {
    return ListView.separated(
      separatorBuilder: (context, index) => Container(
        width: MediaQuery.sizeOf(context).width,
        margin: EdgeInsets.fromLTRB(0, 20, 0, 20),
        color: secondGray,
        height: 1,
      ),
      shrinkWrap: true,
      scrollDirection: Axis.vertical,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: profileProvider.feedList?.length ?? 0,
      itemBuilder: (BuildContext context, int index) {
        return OpenContainer(
          transitionType: ContainerTransitionType.fadeThrough,
          tappable: true,
          transitionDuration: Duration(milliseconds: 1000),
          closedColor: transparent,
          openColor: transparent,
          openBuilder: (context, action) => FeedDetails(
            feedId: profileProvider.feedList?[index].id.toString() ?? "",
          ),
          closedBuilder: (context, action) => _buildFeedContent(index),
        );
      },
    );
  }

  Widget _buildFeedContent(int index) {
    final feedData = profileProvider.feedList?[index];
    if (profileProvider.deleteItemIndex == index &&
        profileProvider.deletecontentLoading) {
      return _deleteFeedShimmer();
    } else {
      return Stack(
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisAlignment: .center,
            crossAxisAlignment: .start,
            children: [
              if ((feedData?.feedContent?.length ?? 0) > 0)
                Utils.postContent(
                  index: index,
                  typeData: "profile",
                  description: feedData?.description ?? "",
                  feedListData:
                      profileProvider.feedList?[index].feedContent ?? [],
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .start,
                  children: [
                    if ((feedData?.feedContent ?? []).isNotEmpty)
                      SizedBox(height: 10),
                    if ((feedData?.feedContent?.length ?? 0) > 0)
                      _buildLikeButton(index),
                    /* END */
                    /* Firends image show */
                    if ((feedData?.feedContent ?? []).isNotEmpty)
                      SizedBox(height: 10),

                    if ((feedData?.feedContent?.length ?? 0) > 0)
                      Utils.friendsImage(
                        friendsImages: feedData?.friends?.toString() ?? "",
                        friendsLike: feedData?.friendsLike?.toString() ?? "",
                      ),

                    if (feedData?.description != "") SizedBox(height: 10),
                    (feedData?.description != "")
                        ? ReadMoreText(
                            feedData?.description.toString() ?? "",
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
                        : const SizedBox.shrink(),
                    if (feedData?.hastegs != null) SizedBox(height: 10),
                    if (feedData?.hastegs != null &&
                        ((feedData?.hastegs?.length ?? 0) > 0))
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        direction: Axis.horizontal,
                        children: List.generate(feedData?.hastegs?.length ?? 0, (
                          hashtagIndex,
                        ) {
                          return IntrinsicWidth(
                            child: MyText(
                              color: colorPrimary,
                              multilanguage: false,
                              text:
                                  "# ${feedData?.hastegs?[hashtagIndex].name.toString() ?? ""}",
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
                    if ((feedData?.feedContent ?? []).isEmpty)
                      SizedBox(height: 10),
                    if ((feedData?.feedContent ?? []).isEmpty)
                      _buildLikeButton(index),
                    if ((feedData?.feedContent ?? []).isEmpty ||
                        (feedData?.friends ?? "").isEmpty)
                      SizedBox(height: 10),
                    /* END */
                    /* Firends image show */
                    if ((feedData?.feedContent ?? []).isEmpty)
                      Utils.friendsImage(
                        friendsImages: feedData?.friends?.toString() ?? "",
                        friendsLike: feedData?.friendsLike?.toString() ?? "",
                      ),

                    /* Time show */
                    Row(
                      spacing: 10,
                      crossAxisAlignment: .center,
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Flexible(
                          fit: FlexFit.loose,
                          child: MyText(
                            color: gray,
                            multilanguage: false,
                            text: Utils.timeAgoCustom(
                              DateTime.parse(
                                feedData?.createdAt.toString() ?? "",
                              ),
                            ),
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textSmall,
                            maxline: 10,
                            fontwaight: FontWeight.w500,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                        Spacer(),
                        /* Delete content only login user button show */
                        if (feedData?.userId.toString() == Constant.userID)
                          InkWell(
                            hoverColor: transparent,
                            highlightColor: transparent,
                            splashColor: transparent,
                            focusColor: transparent,
                            onTap: () async {
                              if (Utils.checkLoginUser(context)) {
                                _editFeed(feedData!);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(15, 5, 15, 5),
                              decoration: BoxDecoration(
                                color: colorAccent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: MyText(
                                color: white,
                                multilanguage: false,
                                text: "Edit",
                                textalign: TextAlign.left,
                                fontsizeNormal: Dimens.textMedium,
                                maxline: 3,
                                fontwaight: FontWeight.w600,
                                overflow: TextOverflow.ellipsis,
                                fontstyle: FontStyle.normal,
                              ),
                            ),
                          ),
                        if (feedData?.userId.toString() == Constant.userID)
                          InkWell(
                            hoverColor: transparent,
                            highlightColor: transparent,
                            splashColor: transparent,
                            focusColor: transparent,
                            onTap: () async {
                              if (Utils.checkLoginUser(context)) {
                                await profileProvider.getDeleteFeed(
                                  index,
                                  feedData?.id.toString() ?? "",
                                );
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(15, 5, 15, 5),
                              decoration: BoxDecoration(
                                color: colorPrimary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: MyText(
                                color: white,
                                multilanguage: true,
                                text: "delete",
                                textalign: TextAlign.left,
                                fontsizeNormal: Dimens.textMedium,
                                maxline: 3,
                                fontwaight: FontWeight.w600,
                                overflow: TextOverflow.ellipsis,
                                fontstyle: FontStyle.normal,
                              ),
                            ),
                          ),
                      ],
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
  }

  void _editFeed(Result feed) async {
    String feedContentJson = jsonEncode(
      feed.feedContent
              ?.map(
                (c) => {
                  'content_type': c.contentType,
                  'image': c.image,
                  'video': c.video,
                },
              )
              .toList() ??
          [],
    );
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UploadFeed(
          feedContentJson: feedContentJson,
          mediaFile: [],
          isEdit: true,
          feedData: feed,
        ),
      ),
    );
    if (result == true) {
      _loadProfileData();
    }
  }

  /* Liske and other button */
  Widget _buildLikeButton(int index) {
    final feedData = profileProvider.feedList?[index];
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
              if (feedData?.isLike == 1)
                LikeWidget(
                  uiType: "feed",
                  contentType: "1",
                  apiType: "feed_api",
                  contentId: feedData?.id.toString() ?? "",
                  isUserLike: feedData?.isUserLike ?? 0,
                  totalLike: feedData?.totalLike ?? 0,
                ),

              if (feedData?.isLike == 1)
                Consumer<CommentProvider>(
                  builder: (context, commentProvider, child) {
                    return Utils.iconWithCount(
                      size: 25,
                      showText: true,
                      iconColor: white,
                      iconPath: Uil.comment_dots,
                      count: Utils.kmbGenerator(feedData?.totalComment ?? 0),
                      onTap: () {
                        final comProvider = Provider.of<CommentProvider>(
                          context,
                          listen: false,
                        );

                        comProvider.clearProvider();

                        Utils.commentSheet(
                          contentType: "1",
                          context: context,
                          videoid: feedData?.id.toString() ?? "",
                          index: index,
                          commentType: "feed",
                          shortVideoList: profileProvider.feedList,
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
                    count: Utils.kmbGenerator(feedData?.totalShare ?? 0),
                    iconPath: Carbon.send_alt,
                    onTap: () {
                      if (Utils.checkLoginUser(context)) {
                        chatProvider.clearProviderShare();
                        _conversationFuture = chatProvider.getConversation(
                          Constant.firebaseId ?? "",
                        );
                        int safePageIndex =
                            ((feedData?.feedContent?.isNotEmpty ?? false) &&
                                (profileProvider.pageIndex ?? 0) <
                                    (feedData!.feedContent?.length ?? 0))
                            ? profileProvider.pageIndex ?? 0
                            : 0;
                        final dataList =
                            (feedData?.feedContent?.isNotEmpty ?? false)
                            ? (feedData?.feedContent?[safePageIndex])
                            : null;

                        final contentURL =
                            ((feedData?.feedContent ?? []).isEmpty)
                            ? feedData?.description ?? ""
                            : (dataList?.contentType == 1)
                            ? (dataList?.image ?? "")
                            : (dataList?.video ?? "");

                        final meType = ((feedData?.feedContent ?? []).isEmpty)
                            ? (TypeMessage.text)
                            : (dataList?.contentType == 1)
                            ? (TypeMessage.image)
                            : (TypeMessage.video);
                        final video = (dataList?.image ?? "");
                        printLog("Feed index  $index ");

                        Utils.showShareModelSheet(
                          context: context,
                          conversationFuture: _conversationFuture,
                          contentId: feedData?.id.toString(),
                          contentType: "3",
                          url: contentURL,
                          messageType: meType,
                          videoThumb: video,
                          dataIndex: index,
                          contentList: profileProvider.feedList ?? [],
                          name: feedData?.userName ?? "",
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
                    contentId: feedData?.id.toString() ?? "",
                    contentType: "3",
                    toUserId: feedData?.userId.toString() ?? "",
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
          isUserLike: feedData?.isBookmark ?? 0,
          contentId: feedData?.id.toString() ?? "",
          screenType: "feed",
          type: "1",
        ),
      ],
    );
  }

  Widget shimmer() {
    return ListView.separated(
      separatorBuilder: (context, index) {
        return index == (10 - 1)
            ? const SizedBox.shrink()
            : Container(
                width: MediaQuery.sizeOf(context).width,
                margin: EdgeInsets.fromLTRB(0, 20, 0, 20),
                color: secondGray,
                height: 1,
              );
      },
      shrinkWrap: true,
      scrollDirection: Axis.vertical,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: 10,
      itemBuilder: (context, index) {
        return Column(
          mainAxisAlignment: .center,
          crossAxisAlignment: .start,
          spacing: 10,
          children: [
            CustomWidget.rectangular(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.sizeOf(context).height * 0.3,
            ),
            // Like, comment, share, gift row (static icons and counts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Column(
                crossAxisAlignment: .start,
                mainAxisAlignment: .start,
                children: [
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
                            const Iconify(
                              Uil.comment_dots,
                              color: gray,
                              size: 22,
                            ),
                            SizedBox(width: 4),
                            CustomWidget.roundcorner(
                              height: 10,
                              width: 24,
                            ), // static comment count
                            SizedBox(width: 14),
                            const Iconify(
                              Carbon.send_alt,
                              color: gray,
                              size: 22,
                            ),
                            SizedBox(width: 4),
                            CustomWidget.roundcorner(
                              height: 10,
                              width: 24,
                            ), // static share count
                            SizedBox(width: 14),
                            const Iconify(Ri.gift_fill, color: gray, size: 22),
                            SizedBox(width: 4),
                            CustomWidget.roundcorner(
                              height: 10,
                              width: 24,
                            ), // static gift count
                          ],
                        ),
                      ),
                      CustomWidget.roundcorner(
                        height: 22,
                        width: 22,
                      ), // bookmark shimmer
                    ],
                  ),
                  // Title and content shimmer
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
                    children: List.generate(4, (index) {
                      return const CustomWidget.roundcorner(
                        width: 90,
                        height: 10,
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _deleteFeedShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
      child: Column(
        mainAxisAlignment: .center,
        crossAxisAlignment: .start,
        children: [
          CustomWidget.roundcorner(
            width: MediaQuery.of(context).size.width,
            height: 10,
          ),
          const CustomWidget.roundcorner(height: 10),
          const CustomWidget.roundcorner(height: 10),
          const CustomWidget.roundcorner(height: 10),
          const CustomWidget.roundcorner(height: 10),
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
          CustomWidget.roundcorner(
            width: MediaQuery.sizeOf(context).width,
            height: 200,
          ),
        ],
      ),
    );
  }

  /* ============================== Feed ============================== */

  /* ============================== Profile Videos ============================== */
  Widget _buildProfileVideos() {
    if (profileProvider.videoLoading && profileProvider.videoList.isEmpty) {
      return _profileVideoShimmer();
    }

    if (profileProvider.videoList.isEmpty) {
      return const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: NoData(),
      );
    }

    return Column(
      children: [
        GridView.builder(
          padding: const EdgeInsets.fromLTRB(2, 2, 2, 12),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: profileProvider.videoList.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 3,
            mainAxisSpacing: 3,
            childAspectRatio: 16 / 9,
          ),
          itemBuilder: (context, index) {
            final post = profileProvider.videoList[index];
            final media = post.feedContent?.firstWhere(
              (item) =>
                  item.contentType == 2 && (item.video?.isNotEmpty ?? false),
              orElse: () => FeedContent(),
            );
            final thumbnail = (media?.image?.isNotEmpty ?? false)
                ? media!.image!
                : (post.image ?? '');

            return InkWell(
              onTap: () => Utils.navigatePage(
                context,
                FeedDetails(feedId: post.id.toString()),
                '2',
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: colorPrimaryDark,
                    child: MyNetworkImage(
                      imagePath: thumbnail,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const Center(
                    child: Icon(
                      Icons.play_circle_fill_rounded,
                      color: white,
                      size: 38,
                    ),
                  ),
                  Positioned(
                    left: 7,
                    bottom: 5,
                    child: Row(
                      children: [
                        const Icon(Icons.play_arrow_rounded, color: white, size: 17),
                        const SizedBox(width: 2),
                        MyText(
                          text: Utils.kmbGenerator(post.totalView ?? 0),
                          color: white,
                          fontsizeNormal: Dimens.textSmall,
                          multilanguage: false,
                          maxline: 1,
                          fontwaight: FontWeight.w600,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        if (profileProvider.videoLoadMore)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Utils.pageLoader(context),
          ),
      ],
    );
  }

  Widget _profileVideoShimmer() {
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 8,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 3,
        mainAxisSpacing: 3,
        childAspectRatio: 16 / 9,
      ),
      itemBuilder: (context, index) => CustomWidget.rectangular(
        width: MediaQuery.sizeOf(context).width / 2,
        height: MediaQuery.sizeOf(context).width * 9 / 32,
      ),
    );
  }

  /* ============================== Profile Videos ============================== */
}

class _TabHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double? height;

  _TabHeaderDelegate({required this.child, required this.height});

  @override
  double get minExtent => height ?? 35;

  @override
  double get maxExtent => height ?? 35;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _TabHeaderDelegate oldDelegate) {
    return false;
  }
}
