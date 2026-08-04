import 'package:flutter/foundation.dart';

import '../content_widget/download_button.dart';
import '../content_widget/like_widget.dart';
import '../../provider/playerprovider.dart';

import '/model/chatmodel/conversionmodel.dart';
import '/pages/commonpage.dart';
import '/pages/content_widget/report_reason_widget.dart';
import '/pages/bottombarpages/profile.dart';
import '/pages/reel_by_music.dart';
import '/provider/chatprovider.dart';
import '/provider/comment_provider.dart';
import '/provider/gift_provider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/model/search_model.dart' as search;
import '/model/shortmodel.dart' as short;
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/bi.dart';
import 'package:iconify_flutter/icons/majesticons.dart';
import 'package:iconify_flutter/icons/ri.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'bookmark_widget.dart';
import 'follow_unfollow_button.dart';
import 'repost_button.dart';

class OtherWidget extends StatefulWidget {
  final List<short.Result>? shortVideoList;
  final List<search.Result>? searchList;
  final String? searchItemType;
  final bool isBookMark;
  final int index;
  const OtherWidget({
    super.key,
    required this.isBookMark,
    required this.index,
    this.shortVideoList,
    this.searchList,
    required this.searchItemType,
  });

  @override
  State<OtherWidget> createState() => _OtherWidgetState();
}

class _OtherWidgetState extends State<OtherWidget> {
  late Future<List<ConversionModel>> _conversationFuture;
  late ChatProvider chatProvider;
  @override
  void initState() {
    super.initState();

    chatProvider = Provider.of<ChatProvider>(context, listen: false);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return otherWidget(
      shortVideoList: widget.shortVideoList,
      searchVideoList: widget.searchList,
      index: widget.index,
    );
  }

  String _buildCollaboratorText(List<Map<String, dynamic>>? collaborators) {
    if (collaborators == null || collaborators.isEmpty) return "";
    final names = collaborators
        .map((c) => c['full_name'] ?? c['user_name'])
        .where((n) => n != null && n.isNotEmpty)
        .cast<String>()
        .toList();
    if (names.isEmpty) return "";
    if (names.length == 1) return "with ${names[0]}";
    if (names.length == 2) return "with ${names[0]} & ${names[1]}";
    return "with ${names[0]}, ${names[1]} +${names.length - 2} more";
  }

  /* anther details show */
  Widget otherWidget({
    List<short.Result>? shortVideoList,
    List<search.Result>? searchVideoList,
    required int index,
  }) {
    dynamic shortList;
    if ((widget.searchItemType == "search_reel")) {
      shortList = (searchVideoList?[index]);
    } else {
      shortList = (shortVideoList?[index]);
    }

    return Row(
      crossAxisAlignment: .end,
      mainAxisAlignment: .end,
      spacing: 20,
      children: [
        /* Channel Name, Reels Title */
        Expanded(
          child: (shortList?.isAd == 0)
              ? Column(
                  mainAxisAlignment: .end,
                  crossAxisAlignment: .start,
                  children: [
                    /* Uploded Reels User Image */
                    Row(
                      crossAxisAlignment: .center,
                      mainAxisAlignment: .start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: 10,
                      children: [
                        /* profile button show */
                        InkWell(
                          splashColor: transparent,
                          focusColor: transparent,
                          highlightColor: transparent,
                          hoverColor: transparent,
                          onTap: () {
                            Utils.navigatePage(
                              context,
                              Profile(
                                isAd: shortList?.isAd ?? 0,
                                toUserId: shortList?.userId.toString() ?? "",
                              ),
                              "2",
                            );
                          },
                          child: kIsWeb
                              ? MyNetworkImage(
                                  width: 34,
                                  height: 34,
                                  radius: 50,
                                  fit: BoxFit.cover,
                                  imagePath:
                                      shortList?.userImage.toString() ?? "",
                                )
                              : Utils.gradientBorder(
                                  thickness: 2,
                                  width: 34,
                                  height: 34,
                                  radius: 50,
                                  child: Padding(
                                    padding: const EdgeInsets.all(2.0),
                                    child: MyNetworkImage(
                                      width: 34,
                                      height: 34,
                                      radius: 50,
                                      fit: BoxFit.cover,
                                      imagePath:
                                          shortList?.userImage.toString() ?? "",
                                    ),
                                  ),
                                ),
                        ),
                        Flexible(
                          fit: FlexFit.loose,
                          child: Column(
                            crossAxisAlignment: .start,
                            mainAxisAlignment: .start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // First line: User name + verified icon
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: InkWell(
                                          splashColor: transparent,
                                          focusColor: transparent,
                                          highlightColor: transparent,
                                          hoverColor: transparent,
                                          onTap: () {
                                            Utils.navigatePage(
                                              context,
                                              Profile(
                                                isAd: shortList?.isAd ?? 0,
                                                toUserId:
                                                    shortList?.userId
                                                        .toString() ??
                                                    "",
                                              ),
                                              "2",
                                            );
                                          },
                                          child: MyText(
                                            color: white,
                                            text: shortList?.userName ?? "",
                                            multilanguage: false,
                                            textalign: TextAlign.left,
                                            fontsizeNormal: Dimens.textMedium,
                                            maxline: 1,
                                            fontwaight: FontWeight.w600,
                                            overflow: TextOverflow.ellipsis,
                                            fontstyle: FontStyle.normal,
                                          ),
                                        ),
                                      ),
                                      if (shortList?.isVerified == 1) ...[
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.verified,
                                          size: 16,
                                          color: blue,
                                        ),
                                      ],
                                      RepostBadge(
                                        visible: shortList?.isRepost == 1,
                                        repostedByName: shortList?.repostedByName,
                                      ),
                                    ],
                                  ),
                                  // Second line: Collaborator text (if any)
                                  if (shortList?.collaborators != null &&
                                      shortList!.collaborators!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: MyText(
                                        color: Colors.white70,
                                        multilanguage: false,
                                        text: _buildCollaboratorText(
                                          shortList!.collaborators,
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
                              Row(
                                crossAxisAlignment: .start,
                                mainAxisAlignment: .start,
                                spacing: 4,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Iconify(
                                    Majesticons.music,
                                    size: 14,
                                    color: white,
                                  ),
                                  Flexible(
                                    fit: FlexFit.loose,
                                    child: MyText(
                                      color: white,
                                      text:
                                          (shortList?.musicTitle == "" &&
                                              (shortList?.musicTitle ?? "")
                                                  .isEmpty)
                                          ? "Title • Original audio"
                                          : shortList?.musicTitle ?? "",
                                      multilanguage: false,
                                      textalign: TextAlign.left,
                                      fontsizeNormal: Dimens.textSmall,
                                      maxline: 1,
                                      fontwaight: FontWeight.w600,
                                      overflow: TextOverflow.ellipsis,
                                      fontstyle: FontStyle.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        /* User folloe Button */
                        if (Constant.userID != shortList?.userId.toString())
                          FollowUnfollowButton(
                            channelType: false,
                            channelId: shortList?.userId.toString(),
                            dataList: shortList,
                            followers: 0,
                            isFollow: shortList?.isFollow ?? 0,
                            uiType: "short",
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    /* Date and View show */
                    Row(
                      children: [
                        Flexible(
                          fit: FlexFit.loose,
                          child: MyText(
                            color: white,
                            text: Utils.dateConvert(
                              shortList?.updatedAt.toString() ?? "",
                              "dd MMM, yyyy",
                            ),
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textMedium,
                            multilanguage: false,
                            maxline: 1,
                            fontwaight: FontWeight.w500,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                        const SizedBox(width: 10),
                        CircleAvatar(radius: 2, backgroundColor: white),
                        const SizedBox(width: 10),
                        Consumer<PlayerProvider>(
                          builder: (context, viewProvider, child) {
                            final viewCount = viewProvider.getView(
                              shortList?.isAd == 0 ? "1" : "3",
                              shortList?.id.toString() ?? "",
                              shortList?.totalView ?? 0,
                            );

                            return MyText(
                              color: white,
                              text: Utils.kmbGenerator(viewCount),
                              textalign: TextAlign.start,
                              fontsizeNormal: Dimens.textMedium,
                              multilanguage: false,
                              maxline: 1,
                              fontwaight: FontWeight.w500,
                              overflow: TextOverflow.ellipsis,
                              fontstyle: FontStyle.normal,
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    /* User Title */
                    if ((shortList?.title.toString() ?? "") != "" &&
                        (shortList?.title.toString() ?? "").isNotEmpty)
                      ReadMoreText(
                        shortList?.title.toString() ?? "",
                        moreStyle: GoogleFonts.inter(
                          fontSize: Dimens.textMedium,
                          fontStyle: FontStyle.normal,
                          color: white,
                          fontWeight: FontWeight.w700,
                        ),
                        lessStyle: GoogleFonts.inter(
                          fontSize: Dimens.textMedium,
                          fontStyle: FontStyle.normal,
                          color: white,
                          fontWeight: FontWeight.w700,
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
                        trimLines: 2,
                      ),
                    /* Firends image show */
                    Utils.friendsImage(
                      friendsImages: shortList?.friends?.toString() ?? "",
                      friendsLike: shortList?.friendsLike?.toString() ?? "",
                    ),
                    if ((shortList?.city ?? "").isNotEmpty &&
                        (shortList?.country ?? "").isNotEmpty)
                      AnimatedContainer(
                        duration: Duration(milliseconds: 400),
                        padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
                        margin: EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                          color: transparent.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Row(
                          mainAxisAlignment: .start,
                          crossAxisAlignment: .center,
                          mainAxisSize: MainAxisSize.min,
                          spacing: 2,
                          children: [
                            const Iconify(
                              Majesticons.location_marker,
                              size: 14,
                              color: white,
                            ),
                            if ((shortList?.city ?? "").isNotEmpty &&
                                (shortList?.country ?? "").isNotEmpty)
                              Flexible(
                                fit: FlexFit.loose,
                                child: MyText(
                                  color: white,
                                  multilanguage: false,
                                  text:
                                      "${shortList?.city ?? ""}, ${shortList?.country ?? ""}",
                                  textalign: TextAlign.left,
                                  fontsizeNormal: Dimens.textSmall,
                                  maxline: 2,
                                  fontwaight: FontWeight.w600,
                                  overflow: TextOverflow.ellipsis,
                                  fontstyle: FontStyle.normal,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                )
              : _adsUI(),
        ),
        /* Like, Dislike, Comment, Share and More Buttons*/
        _likeOtherWidget(
          shortVideoList: shortVideoList,
          searchVideoList: searchVideoList,
          index: index,
        ),
      ],
    );
  }
  /* Widget Ads view */

  Widget _adsUI() {
    dynamic shortList;
    if ((widget.searchItemType == "search_reel")) {
      shortList = widget.searchList?[widget.index];
    } else {
      shortList = widget.shortVideoList?[widget.index];
    }
    return Column(
      crossAxisAlignment: .start,
      mainAxisAlignment: .start,
      children: [
        /* Uploded Reels User Image */
        InkWell(
          onTap: () {
            Utils.navigatePage(
              context,
              Profile(
                toUserId: shortList?.userId.toString() ?? "",
                isAd: shortList?.isAd ?? 0,
              ),
              "2",
            );
          },
          child: Row(
            children: [
              /* profile button show */
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                highlightColor: transparent,
                hoverColor: transparent,
                onTap: () {
                  Utils.navigatePage(
                    context,
                    Profile(
                      isAd: shortList?.isAd ?? 0,
                      toUserId: shortList?.userId.toString() ?? "",
                    ),
                    "2",
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: MyNetworkImage(
                    width: 25,
                    height: 25,
                    fit: BoxFit.cover,
                    imagePath: shortList?.userImage.toString() ?? "",
                  ),
                ),
              ),
              SizedBox(width: 12),
              Flexible(
                fit: FlexFit.loose,
                child: MyText(
                  color: white,
                  text: shortList?.userName.toString() ?? "",
                  multilanguage: false,
                  textalign: TextAlign.left,
                  fontsizeNormal: Dimens.textTitle,
                  maxline: 1,
                  fontwaight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.verified, size: 16, color: blue),
              const SizedBox(width: 10),
              /* User Subscribe Button */
              if (Constant.userID != shortList?.userId.toString())
                FollowUnfollowButton(
                  channelType: false,
                  channelId: shortList?.userId.toString(),
                  dataList: shortList,
                  followers: 0,
                  isFollow: shortList?.isFollow ?? 0,
                  uiType: "short_ads",
                ),
            ],
          ),
        ),
        SizedBox(height: 12),
        AnimatedContainer(
          duration: Duration(milliseconds: 400),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: transparent.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: .center,
                mainAxisAlignment: .start,
                spacing: 10,
                children: [
                  MyNetworkImage(
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    imagePath: shortList?.userImage ?? "",
                  ),
                  Flexible(
                    fit: FlexFit.loose,
                    child: MyText(
                      color: white,
                      text: shortList?.userName ?? "",
                      multilanguage: false,
                      textalign: TextAlign.justify,
                      fontsizeNormal: Dimens.textTitle,
                      maxline: 3,
                      fontwaight: FontWeight.w600,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              AnimatedContainer(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                duration: Duration(milliseconds: 600),
                decoration: BoxDecoration(
                  color: colorAccent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: InkWell(
                  splashColor: transparent,
                  focusColor: transparent,
                  highlightColor: transparent,
                  hoverColor: transparent,
                  onTap: () {
                    if (shortList?.redirectUrl != "" &&
                        (shortList?.redirectUrl ?? "").isNotEmpty) {
                      Utils.navigatePage(
                        context,
                        Commonpage(
                          title: "",
                          url: shortList?.redirectUrl ?? "",
                          multilanguage: false,
                        ),
                        "2",
                      );
                    } else {
                      Utils.displaySuccessMotionToast(
                        context,
                        "fail",
                        "No URL found",
                        false,
                      );
                    }
                  },
                  child: Row(
                    crossAxisAlignment: .center,
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Flexible(
                        fit: FlexFit.tight,
                        child: MyText(
                          color: white,
                          multilanguage: true,
                          text: "call_to_action",
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textMedium,
                          maxline: 1,
                          fontwaight: FontWeight.w600,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ),
                      SizedBox(width: 10),
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: white,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10),
        AnimatedContainer(
          duration: Duration(milliseconds: 400),
          padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
          decoration: BoxDecoration(
            color: transparent.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            mainAxisAlignment: .start,
            crossAxisAlignment: .center,
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              const Iconify(Majesticons.megaphone_line, size: 14, color: white),
              Flexible(
                fit: FlexFit.loose,
                child: MyText(
                  color: white,
                  multilanguage: true,
                  text: "sponsored",
                  textalign: TextAlign.left,
                  fontsizeNormal: Dimens.textSmall,
                  maxline: 2,
                  fontwaight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _likeOtherWidget({
    List<short.Result>? shortVideoList,
    List<search.Result>? searchVideoList,
    required int index,
  }) {
    dynamic shortList;
    if (widget.searchItemType == "search_reel") {
      shortList = (searchVideoList?[index]);
    } else {
      shortList = (shortVideoList?[index]);
    }
    return /* Like, Dislike, Comment, Share and More Buttons*/ Column(
      mainAxisAlignment: .end,
      crossAxisAlignment: .center,

      children: [
        // Like Button With Like Count
        if (shortList?.isAd == 1 || shortList?.isLike == 1) ...[
          LikeWidget(
            uiType: "short",
            contentType: shortList?.isAd == 0 ? "1" : "3",
            apiType: "short_api",
            contentId: shortList?.id.toString() ?? "",
            isUserLike: shortList?.isUserLike ?? 0,
            totalLike: shortList?.totalLike ?? 0,
          ),
          SizedBox(height: 12),
        ],

        if (shortList?.isAd == 1 || shortList?.isComment == 1) ...[
          // Commenet Button Bottom Sheet Open
          Consumer<CommentProvider>(
            builder: (context, commentProvider, child) {
              return _buildIconText(
                onTap: () {
                  final comProvider = Provider.of<CommentProvider>(
                    context,
                    listen: false,
                  );

                  comProvider.clearProvider();

                  Utils.commentSheet(
                    contentType: shortList?.isAd == 0 ? "1" : "2",
                    context: context,
                    videoid: shortList?.id.toString() ?? "",
                    index: index,
                    commentType: "short",
                    shortVideoList: shortVideoList ?? [],
                  );
                },
                color: white,
                count: shortList?.totalComment ?? 0,
                iconName: Uil.comment,
              );
            },
          ),
          SizedBox(height: 12),
        ],
        // Bookmark button
        if (!widget.isBookMark) ...[
          BookmarkWidget(
            isUserLike: shortList?.isBookmark ?? 0,
            type: (shortList?.isAd == 0) ? "2" : "3",
            contentId: shortList?.id.toString() ?? "",
            size: 32,
          ),
          SizedBox(height: 12),
        ],
        // Repost Button
        if (shortList?.isAd == 0) ...[
          RepostButton(
            contentId: shortList?.id.toString() ?? '',
            contentType: '1',
            ownerUserId: shortList?.userId.toString() ?? '',
            initiallyReposted: shortList?.isUserRepost == 1,
            initialCount: shortList?.totalRepost ?? 0,
            size: 30,
          ),
          const SizedBox(height: 12),
        ],
        // Share Button
        Consumer<ChatProvider>(
          builder: (context, chatProvider, chile) {
            return _buildIconText(
              onTap: () {
                if (Utils.checkLoginUser(context)) {
                  chatProvider.clearProviderShare();
                  _conversationFuture = chatProvider.getConversation(
                    Constant.firebaseId ?? "",
                  );
                  final contentURL = (shortList?.isAd == 0)
                      ? shortList?.content ?? ""
                      : shortList?.contentType == 1
                      ? (shortList?.image ?? "")
                      : (shortList?.video ?? "");

                  final meType = (shortList?.isAd == 0)
                      ? TypeMessage.video
                      : shortList?.contentType == 1
                      ? (TypeMessage.image)
                      : (TypeMessage.video);

                  final contentTYPE = (shortList?.isAd == 0) ? "1" : "4";
                  final image = (shortList?.isAd == 0)
                      ? (shortList?.portraitImg ?? "")
                      : shortList?.image ?? "";
                  printLog(
                    "My Image video and isAD== $meType == $contentTYPE === $contentURL === $image iSADD ${shortList?.isAd}",
                  );

                  Utils.showShareModelSheet(
                    context: context,
                    conversationFuture: _conversationFuture,
                    contentId: shortList?.id.toString(),
                    contentType: contentTYPE,
                    url: contentURL,
                    messageType: meType,
                    videoThumb: image,
                    name: shortList?.userName ?? "",
                    dataIndex: index,
                    contentList: shortVideoList ?? [],
                  );
                }
              },
              color: white,
              count: shortList?.totalShare ?? 0,
              isShowText: true,
              iconName: Bi.send,
            );
          },
        ),
        SizedBox(height: 12),
        /* Report buttton */
        if (shortList?.isAd == 0) ...[
          ReportReasonWidget(
            contentType: "short",
            reelId: shortList?.id.toString() ?? "",
            reportUserId: shortList?.userId.toString() ?? "",
          ),
          SizedBox(height: 12),
        ],
        /* Download button */
        if (shortList?.isDownload == 1 || shortList?.isAd == 0) ...[
          DownloadButton(
            result: (widget.searchItemType != "search_reel")
                ? shortVideoList ?? []
                : searchVideoList ?? [],
            index: index,
          ),
          SizedBox(height: 12),
        ],
        /* Gift Send button */
        if (shortList?.isAd == 0) ...[
          InkWell(
            onTap: () async {
              final giftProvider = Provider.of<GiftProvider>(
                context,
                listen: false,
              );

              Utils.moreBottomSheet(
                context: context,
                shortIndex: index,
                contentId: shortList?.id.toString() ?? "",
                contentType: "2",
                toUserId: shortList?.userId.toString() ?? "",
              );
              giftProvider.clearProvider();

              giftProvider.getProfile();
              giftProvider.fetchGift(0);
            },
            child: const Iconify(Ri.gift_fill, size: 25, color: white),
          ),
          SizedBox(height: 12),
        ],
        /* Music Sticker */
        if (shortList?.isAd == 0)
          musicStickerIcon(
            shortVideoList: shortVideoList,
            searchVideoList: searchVideoList,
            index: index,
          ),
      ],
    );
  }

  Widget musicStickerIcon({
    List<short.Result>? shortVideoList,
    List<search.Result>? searchVideoList,
    required int index,
  }) {
    dynamic shortList;
    if ((widget.searchItemType == "search_reel")) {
      shortList = (searchVideoList?[index]);
    } else {
      shortList = (shortVideoList?[index]);
    }
    if ((shortList.musicImage ?? "").isEmpty) {
      return const SizedBox.shrink();
    } else {
      return InkWell(
        splashColor: transparent,
        focusColor: transparent,
        highlightColor: transparent,
        hoverColor: transparent,
        onTap: () {
          Utils.navigatePage(
            context,
            ReelByMusic(
              musicId: shortList.musicId.toString(),
              image: shortList.musicImage.toString(),
              name: shortList.musicTitle.toString(),
              url: shortList.musicAudio.toString(),
            ),
            "2",
          );
        },
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Stack(
            children: [
              // BORDER LAYER
              ClipPath(
                clipper: BottomRightInwardCurveClipper(),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: white, // border color
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              ClipPath(
                clipper: BottomRightInwardCurveClipper(), // custom shape
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: transparent,
                    border: Border.all(
                      width: 2,
                      color: white,
                      style: BorderStyle.solid,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: MyNetworkImage(
                    radius: 14,
                    imagePath: shortList.musicImage ?? "",
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // MUSIC BADGE (same style as your example)
              Positioned(
                right: -2,
                bottom: -2,
                child: const Iconify(Majesticons.music, size: 18, color: white),
              ),
            ],
          ),
        ),
      );
    }
  }

  /* comman icon and text */
  Widget _buildIconText({
    required VoidCallback onTap,
    String? iconName,
    int? count,
    bool? isShowText,
    Color? color,
  }) {
    return Column(
      crossAxisAlignment: .center,
      mainAxisAlignment: .start,
      spacing: 4,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Iconify(iconName ?? "", size: 32, color: color ?? white),
        ),
        if (isShowText ?? true)
          MyText(
            color: white,
            text: Utils.kmbGenerator(count ?? 0),
            multilanguage: false,
            textalign: TextAlign.center,
            fontsizeNormal: Dimens.textMedium,
            maxline: 1,
            fontwaight: FontWeight.w600,
            overflow: TextOverflow.ellipsis,
            fontstyle: FontStyle.normal,
          ),
      ],
    );
  }
}

class BottomRightInwardCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    double radius = 20;

    Path path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height - radius);

    path.arcToPoint(
      Offset(size.width - radius, size.height),
      radius: Radius.circular(radius),
      clockwise: false,
    );

    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
