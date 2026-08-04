import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/icons/carbon.dart';
import 'package:iconify_flutter/icons/ri.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'package:syfplus/model/feedmodel.dart' as feedmodel;

import '../pages/uploadfeed.dart';
import '/widget/nodata.dart';
import '../pages/content_widget/bookmark_widget.dart';
import '../pages/content_widget/follow_unfollow_button.dart';
import '/pages/content_widget/like_widget.dart';
import '/provider/feed_details_provider.dart';
import '/utils/color.dart';
import '../model/chatmodel/conversionmodel.dart';
import '../pages/bottombar.dart';
import '../pages/bottombarpages/profile.dart';
import '../provider/chatprovider.dart';
import '../provider/comment_provider.dart';
import '../provider/gift_provider.dart';
import '../provider/report_reason_provider.dart';
import '../utils/constant.dart';
import '../utils/dimens.dart';
import '../utils/utils.dart';
import '../widget/mynetworkimg.dart';
import '../widget/mytext.dart';
import 'showpostcontent.dart';

class FeedDetails extends StatefulWidget {
  final String? feedId;
  final String? initialCommentId;
  const FeedDetails({
    super.key,
    required this.feedId,
    this.initialCommentId,
  });

  @override
  State<FeedDetails> createState() => _FeedDetailsState();
}

class _FeedDetailsState extends State<FeedDetails> {
  late Future<List<ConversionModel>> _conversationFuture;
  late FeedDetailsProvider feedProvider;
  final Map<int, ValueNotifier<int>> pageNotifier = {};
  final Map<int, bool> _swipeForward = {};
  bool _openedInitialComment = false;
  @override
  void initState() {
    super.initState();
    feedProvider = Provider.of<FeedDetailsProvider>(context, listen: false);
    _fetchFeedDetails();
  }

  Future<void> _fetchFeedDetails() async {
    await feedProvider.getFeedDetails(widget.feedId.toString());
    _openInitialCommentIfNeeded();
  }

  void _openInitialCommentIfNeeded() {
    if (_openedInitialComment ||
        (widget.initialCommentId?.trim().isEmpty ?? true) ||
        !mounted ||
        (feedProvider.feedDetailsModel.result?.isEmpty ?? true)) {
      return;
    }
    _openedInitialComment = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final feedLi = feedProvider.feedDetailsModel.result![0];
      final comProvider = Provider.of<CommentProvider>(context, listen: false);
      comProvider.clearProvider();
      Utils.commentSheet(
        contentType: feedLi.isAd == 0 ? "1" : "2",
        context: context,
        videoid: feedLi.id.toString(),
        index: 0,
        commentType: "feed",
        shortVideoList: feedProvider.feedDetailsModel.result ?? [],
        initialCommentId: widget.initialCommentId,
      );
    });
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
      appBar: Utils.myAppBarWithBack(context, "feed_details", true),
      body: Consumer<FeedDetailsProvider>(
        builder: (context, feedprovider, child) {
          return buildFeed();
        },
      ),
    );
  }

  Widget buildFeed() {
    if (feedProvider.loading) {
      return Utils.buildFeedShimmer(context);
    } else {
      if (feedProvider.feedDetailsModel.status == 200 &&
          (feedProvider.feedDetailsModel.result?.length ?? 0) > 0) {
        return _buildFeedItemData();
      } else {
        return NoData();
      }
    }
  }

  String _buildCollaboratorText(List<dynamic> collaborators) {
    final names = collaborators
        .map((c) => c['full_name'] ?? c['user_name'])
        .where((n) => n.isNotEmpty)
        .toList();
    if (names.isEmpty) return "";
    if (names.length == 1) return "with ${names.first}";
    if (names.length == 2) return "with ${names[0]} & ${names[1]}";
    return "with ${names[0]}, ${names[1]} +${names.length - 2} more";
  }

  Widget _buildFeedItemData() {
    final feedLi = feedProvider.feedDetailsModel.result?[0];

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
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // First line: User name + verified icon
                              Row(
                                children: [
                                  Flexible(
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
                                  if (feedLi?.isVerified == 1) ...[
                                    const SizedBox(width: 2),
                                    const Icon(
                                      Icons.verified,
                                      color: blue,
                                      size: 16,
                                    ),
                                  ],
                                ],
                              ),
                              // Second line: Collaborator text (if any)
                              if (feedLi?.collaborators != null &&
                                  feedLi!.collaborators!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: MyText(
                                    color: Colors.white70,
                                    multilanguage: false,
                                    text: _buildCollaboratorText(
                                      feedLi.collaborators!,
                                    ),
                                    textalign: TextAlign.left,
                                    fontsizeNormal: Dimens.textSmall,
                                    maxline: 2,
                                    fontwaight: FontWeight.w400,
                                    overflow: TextOverflow.ellipsis,
                                    fontstyle: FontStyle.normal,
                                  ),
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
                    Constant.userID == (feedLi?.userId.toString() ?? "")
                        ? InkWell(
                            onTap: () => _editFeed(feedLi!),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          )
                        : Row(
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
                                    reportUserId:
                                        feedLi?.userId.toString() ?? "",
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
            postContent(
              index: 0,
              typeData: "feed",
              description: feedLi?.description ?? "",
              feedListData: feedLi?.feedContent ?? [],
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
                  if ((feedLi?.feedContent?.length ?? 0) > 0)
                    _buildLikeButton(),
                  /* END */
                  /* Firends image show */
                  if ((feedLi?.feedContent?.length ?? 0) > 0)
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
                  if ((feedLi?.feedContent ?? []).isEmpty) SizedBox(height: 10),
                  if ((feedLi?.feedContent ?? []).isEmpty) _buildLikeButton(),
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
        Utils.showGift(index: 0),
      ],
    );
  }

  void _editFeed(feedmodel.Result feed) async {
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
      _fetchFeedDetails();
    }
  }

  Widget _buildLikeButton() {
    final feedLi = feedProvider.feedDetailsModel.result?[0];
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
                          index: 0,
                          commentType: "feed",
                          shortVideoList:
                              feedProvider.feedDetailsModel.result ?? [],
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
                                (feedProvider.pageIndex ?? 0) <
                                    (feedLi!.feedContent?.length ?? 0))
                            ? feedProvider.pageIndex ?? 0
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
                        printLog("Feed index  0 ");

                        Utils.showShareModelSheet(
                          context: context,
                          conversationFuture: _conversationFuture,
                          contentId: feedLi?.id.toString(),
                          contentType: "3",
                          url: contentURL,
                          messageType: meType,
                          videoThumb: video,
                          dataIndex: 0,
                          contentList:
                              feedProvider.feedDetailsModel.result ?? [],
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
                    shortIndex: 0,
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

  Widget postContent({
    required int index,
    String? description,
    typeData,
    List<feedmodel.FeedContent>? feedListData,
  }) {
    return Consumer<FeedDetailsProvider>(
      builder: (context, feedProvider, child) {
        final int contentLength = feedListData?.length ?? 0;
        final feedList = feedListData;
        final currentPageNotifier = pageNotifier.putIfAbsent(
          index,
          () => ValueNotifier(0),
        );
        final lastPageIndex = contentLength > 0 ? contentLength - 1 : 0;
        final safePageIndex = currentPageNotifier.value.clamp(0, lastPageIndex);

        if (currentPageNotifier.value != safePageIndex) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final notifier = pageNotifier[index];
            if (notifier != null && notifier.value != safePageIndex) {
              notifier.value = safePageIndex;
            }
          });
        }

        void onPageChanged(int pageIndex) {
          if (pageIndex >= 0 && pageIndex < contentLength) {
            pageNotifier[index]?.value = pageIndex;

            feedProvider.setChanges(pageIndex);

            VideoControllerManager.pauseAllExcept(index, pageIndex);
          }
        }

        if ((feedList?.length ?? 0) > 0) {
          return Column(
            children: [
              Container(
                constraints: BoxConstraints(maxHeight: 350),
                child: Stack(
                  children: [
                    GestureDetector(
                      onHorizontalDragEnd: (details) {
                        final current = currentPageNotifier.value.clamp(
                          0,
                          lastPageIndex,
                        );
                        final velocity = details.primaryVelocity ?? 0;
                        if (velocity < 0 &&
                            current < (feedList?.length ?? 1) - 1) {
                          _swipeForward[index] = true;
                          onPageChanged(current + 1);
                        } else if (velocity > 0 && current > 0) {
                          _swipeForward[index] = false;
                          onPageChanged(current - 1);
                        }
                      },
                      child: ValueListenableBuilder<int>(
                        valueListenable: currentPageNotifier,
                        builder: (context, pageIndex, _) {
                          final safePageIndex = pageIndex.clamp(
                            0,
                            lastPageIndex,
                          );
                          final isForward = _swipeForward[index] ?? true;
                          return AnimatedSwitcher(
                            duration: Duration(milliseconds: 300),
                            switchInCurve: Curves.easeIn,
                            transitionBuilder: (child, animation) {
                              final begin = Offset(isForward ? 1.0 : -1.0, 0.0);
                              return SlideTransition(
                                position: Tween<Offset>(
                                  begin: begin,
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              );
                            },
                            child: (feedList?[safePageIndex].contentType == 1)
                                ? MyNetworkImage(
                                    key: ValueKey(
                                      'img_${index}_$safePageIndex',
                                    ),
                                    width: MediaQuery.of(context).size.width,
                                    height: MediaQuery.sizeOf(context).height,
                                    radius: 0,
                                    fit: BoxFit.cover,
                                    imagePath:
                                        feedList?[safePageIndex].image
                                            .toString() ??
                                        "",
                                  )
                                : VideoPlayerWidget(
                                    key: ValueKey(
                                      'vid_${index}_$safePageIndex',
                                    ),
                                    mainIndex: index,
                                    pagePos: safePageIndex,
                                    imageUrl:
                                        feedList?[safePageIndex].image ?? "",
                                    videoUrl:
                                        feedList?[safePageIndex].video ?? "",
                                  ),
                          );
                        },
                      ),
                    ),
                    /* Total feed count show */
                    if ((feedList?.length ?? 0) > 1)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: ValueListenableBuilder<int>(
                          valueListenable: currentPageNotifier,
                          builder: (context, value, _) {
                            final safeValue = value.clamp(0, lastPageIndex);
                            return AnimatedContainer(
                              duration: Duration(milliseconds: 500),
                              padding: EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: black.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: MyText(
                                color: white,
                                maxline: 1,
                                text:
                                    "${safeValue + 1}/${feedList?.length ?? 0}",
                                fontsizeNormal: Dimens.textSmall,
                                multilanguage: false,
                                textalign: TextAlign.center,
                                fontwaight: FontWeight.w500,
                              ),
                            );
                          },
                        ),
                      ),

                    /* Full screen show button */
                    ValueListenableBuilder(
                      valueListenable: currentPageNotifier,
                      builder: (context, value, child) {
                        final safeValue = value.clamp(0, lastPageIndex);
                        if (feedList?[safeValue].contentType == 1) {
                          return Positioned(
                            bottom: 10,
                            right: 10,
                            child: InkWell(
                              splashColor: transparent,
                              highlightColor: transparent,
                              hoverColor: transparent,
                              focusColor: transparent,
                              onTap: () {
                                Utils.navigatePage(
                                  context,
                                  ShowPostContent(
                                    type: typeData,
                                    clickPos: safeValue,
                                    title: description ?? "",
                                    postContent: feedList ?? [],
                                  ),
                                  "2",
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: white.withValues(alpha: 0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.fullscreen,
                                  size: 20,
                                  color: black,
                                ),
                              ),
                            ),
                          );
                        } else {
                          return SizedBox.shrink();
                        }
                      },
                    ),
                    /* Left side show */
                    ValueListenableBuilder(
                      valueListenable: currentPageNotifier,
                      builder: (context, value, child) {
                        final safeValue = value.clamp(0, lastPageIndex);
                        if (feedList?[safeValue].contentType == 2) {
                          return Positioned(
                            bottom: 10,
                            left: 10,
                            child: InkWell(
                              splashColor: transparent,
                              highlightColor: transparent,
                              hoverColor: transparent,
                              focusColor: transparent,
                              onTap: () {
                                Utils.navigatePage(
                                  context,
                                  ShowPostContent(
                                    type: typeData,
                                    clickPos: safeValue,
                                    title: description ?? "",
                                    postContent: feedList ?? [],
                                  ),
                                  "2",
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: white.withValues(alpha: 0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.fullscreen,
                                  size: 20,
                                  color: black,
                                ),
                              ),
                            ),
                          );
                        } else {
                          return SizedBox.shrink();
                        }
                      },
                    ),
                  ],
                ),
              ),
              if ((feedList?.length ?? 0) > 1)
                ValueListenableBuilder<int>(
                  valueListenable: currentPageNotifier,
                  builder: (context, value, _) {
                    final safeValue = value.clamp(0, lastPageIndex);
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: BouncingScrollPhysics(),
                      padding: EdgeInsets.only(
                        left: 20,
                        top: 10,
                        bottom: 0,
                        right: 20,
                      ),
                      child: Row(
                        crossAxisAlignment: .center,
                        mainAxisAlignment: .center,
                        spacing: 4,
                        children: List.generate(feedList?.length ?? 0, (
                          position,
                        ) {
                          final isActive = position == safeValue;
                          return AnimatedContainer(
                            duration: Duration(milliseconds: 1000),
                            height: isActive ? 10 : 5,
                            width: isActive ? 10 : 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isActive ? blue : white,
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),
            ],
          );
        } else {
          return SizedBox.shrink();
        }
      },
    );
  }
}
