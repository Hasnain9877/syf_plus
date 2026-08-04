import 'package:flutter/foundation.dart';

import '/pages/content_widget/comment_replay_widget.dart';
import '/pages/login.dart';
import '/provider/comment_provider.dart';
import '/provider/comment_replay_provider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';

class CommentWidget extends StatefulWidget {
  final String? conetentId, commentType, contentType;
  final int? index;
  final List? contentList;
  final String? initialCommentId;

  const CommentWidget({
    super.key,
    required this.contentType,
    required this.conetentId,
    required this.commentType,
    required this.index,
    required this.contentList,
    this.initialCommentId,
  });

  @override
  State<CommentWidget> createState() => _CommentWidgetState();
}

class _CommentWidgetState extends State<CommentWidget> {
  late CommentProvider commentProvider;
  final commentController = TextEditingController();
  ScrollController commentListController = ScrollController();
  ScrollController replaycommentController = ScrollController();
  final Map<int, GlobalKey> _commentKeys = {};
  bool _initialCommentHandled = false;

  List emoji = [
    "😀",
    "🥰",
    "👍",
    "👌",
    "💋",
    "❤️",
    "💚",
    "🫲",
    "👎",
    "😻",
    "💝",
    "💚",
    "💙",
  ];

  @override
  void initState() {
    commentProvider = Provider.of<CommentProvider>(context, listen: false);
    commentListController.addListener(_scrollListener);

    getApi();
    super.initState();
  }

  Future<void> getApi() async {
    await _fetchCommentNewData(0);
    await _revealInitialComment();
  }

  Future<void> _revealInitialComment() async {
    if (_initialCommentHandled) return;
    final targetId = widget.initialCommentId?.trim() ?? '';
    if (targetId.isEmpty) return;

    int index = commentProvider.commentList?.indexWhere(
          (item) => item.id?.toString() == targetId,
        ) ??
        -1;

    while (index < 0 &&
        (commentProvider.currentPageComment ?? 0) <
            (commentProvider.totalPageComment ?? 0)) {
      await _fetchCommentNewData(commentProvider.currentPageComment ?? 0);
      index = commentProvider.commentList?.indexWhere(
            (item) => item.id?.toString() == targetId,
          ) ??
          -1;
    }

    _initialCommentHandled = true;
    if (!mounted || index < 0) return;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final keyContext = _commentKeys[index]?.currentContext;
      if (keyContext != null) {
        Scrollable.ensureVisible(
          keyContext,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          alignment: 0.25,
        );
      }
    });
  }

  /* Comment Data */
  void _scrollListener() {
    if (!commentListController.hasClients) return;
    if (commentListController.offset >=
            commentListController.position.maxScrollExtent &&
        !commentListController.position.outOfRange &&
        (commentProvider.currentPageComment ?? 0) <
            (commentProvider.totalPageComment ?? 0)) {
      commentProvider.setCommentLoadMore(false);
      _fetchCommentNewData(commentProvider.currentPageComment ?? 0);
    }
  }

  Future<void> _fetchCommentNewData(int? nextPage) async {
    await commentProvider.getComment(
      widget.conetentId ?? "",
      (nextPage ?? 0) + 1,
      widget.commentType,
      widget.contentType,
    );
  }

  @override
  void dispose() {
    commentListController.removeListener(_scrollListener);
    commentListController.dispose();
    commentProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CommentProvider>(
      builder: (context, commentProvider, child) {
        return AnimatedPadding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          duration: Duration(milliseconds: 100),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.75,
            width: MediaQuery.sizeOf(context).width,
            child: Column(
              children: [
                // Header with Close Icon
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 20, 14, 20),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Expanded(
                        child: MyText(
                          color: white,
                          multilanguage: true,
                          text: "comments",
                          fontsizeNormal: 15,
                          fontstyle: FontStyle.normal,
                          fontwaight: FontWeight.w600,
                          maxline: 1,
                          overflow: TextOverflow.ellipsis,
                          textalign: TextAlign.center,
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(5),
                        onTap: () {
                          Navigator.pop(context);
                          commentController.clear();
                          commentProvider.clearProvider();
                          FocusManager.instance.primaryFocus?.unfocus();
                        },
                        child: const Icon(Icons.close, color: white, size: 20),
                      ),
                    ],
                  ),
                ),

                // Optional: comment list or other content here
                SizedBox(height: 10),
                Expanded(child: _buildCommentListData()),
                SizedBox(height: 10),
                commentProvider.isReplayCommet == 0
                    ? Utils.buildGradLine()
                    : const SizedBox.shrink(),
                commentProvider.isReplayCommet == 1
                    ? _buildCommentUI()
                    : const SizedBox.shrink(),
                // Comment input field
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: SafeArea(
                    child: Column(
                      crossAxisAlignment: .start,
                      mainAxisAlignment: .start,
                      spacing: 10,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Row(
                            crossAxisAlignment: .start,
                            mainAxisAlignment: .start,
                            spacing: 10,
                            children: List.generate(emoji.length, (index) {
                              return InkWell(
                                splashColor: transparent,
                                focusColor: transparent,
                                highlightColor: transparent,
                                hoverColor: transparent,
                                onTap: () {
                                  commentController.text +=
                                      emoji[index]; // move cursor to end
                                  commentController.selection =
                                      TextSelection.fromPosition(
                                        TextPosition(
                                          offset: commentController.text.length,
                                        ),
                                      );
                                  if (mounted) {
                                    setState(() {});
                                  }
                                },
                                child: MyText(
                                  color: white,
                                  multilanguage: false,
                                  text: emoji[index],
                                  fontsizeNormal: Dimens.textlargeBig,
                                  fontstyle: FontStyle.normal,
                                  fontwaight: FontWeight.w600,
                                  maxline: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textalign: TextAlign.start,
                                ),
                              );
                            }),
                          ),
                        ),
                        Row(
                          crossAxisAlignment: .center,
                          mainAxisAlignment: .start,
                          spacing: 10,
                          children: [
                            MyNetworkImage(
                              height: 35,
                              width: 35,
                              radius: 200,
                              fit: BoxFit.cover,
                              imagePath: Constant.userImage ?? "",
                            ),
                            Expanded(
                              child: TextFormField(
                                controller: commentController,
                                maxLines: 1,
                                textAlign: TextAlign.start,
                                showCursor: true,
                                cursorColor: white,
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.go,
                                onFieldSubmitted: (value) {
                                  if (Constant.userID == null) {
                                    if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    }
                                    Utils.navigatePage(context, Login(), "2");
                                  } else {
                                    if (commentController.text.isEmpty) {
                                      Utils.displaySuccessMotionToast(
                                        context,
                                        "error",
                                        "Please Enter Your Comment",
                                        false,
                                      );
                                    } else {
                                      commentProvider.getAddcomment(
                                        widget.index ?? 0,
                                        widget.conetentId ?? "",
                                        commentController.text,
                                        widget.contentList ?? [],
                                        widget.commentType,
                                        widget.contentType ?? "",
                                      );

                                      commentController.clear();
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                    }
                                  }
                                },
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: transparent,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(100),
                                    borderSide: BorderSide(
                                      width: 1,
                                      color: white.withValues(alpha: .35),
                                      style: BorderStyle.solid,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(100),
                                    borderSide: BorderSide(
                                      width: 1,
                                      color: white.withValues(alpha: .35),
                                      style: BorderStyle.solid,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(100),
                                    borderSide: BorderSide(
                                      width: 1,
                                      color: white.withValues(alpha: .35),
                                      style: BorderStyle.solid,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(100),
                                    borderSide: BorderSide(
                                      width: 1,
                                      color: white.withValues(alpha: .35),
                                      style: BorderStyle.solid,
                                    ),
                                  ),
                                  hintText: "Add Comments",
                                  hintStyle: GoogleFonts.lato(
                                    fontSize: Dimens.textMedium,
                                    fontWeight: FontWeight.w400,
                                    fontStyle: FontStyle.normal,
                                    color: white,
                                  ),
                                  constraints: BoxConstraints(maxHeight: 40),
                                  contentPadding: EdgeInsets.only(
                                    left: 10,
                                    right: 6,
                                  ),
                                ),
                                style: GoogleFonts.lato(
                                  fontSize: Dimens.textMedium,
                                  fontWeight: FontWeight.w600,
                                  fontStyle: FontStyle.normal,
                                  color: white,
                                ),
                              ),
                            ),
                            InkWell(
                              splashColor: transparent,
                              focusColor: transparent,
                              highlightColor: transparent,
                              hoverColor: transparent,
                              onTap: () async {
                                if (Constant.userID == null) {
                                  if (Navigator.canPop(context)) {
                                    Navigator.pop(context);
                                  }
                                  Utils.navigatePage(context, Login(), "2");
                                } else {
                                  if (commentController.text.isEmpty) {
                                    Utils.displaySuccessMotionToast(
                                      context,
                                      "error",
                                      "Please Enter Your Comment",
                                      false,
                                    );
                                  } else {
                                    commentProvider.getAddcomment(
                                      widget.index ?? 0,
                                      widget.conetentId ?? "",
                                      commentController.text,
                                      widget.contentList ?? [],
                                      widget.commentType,
                                      widget.contentType ?? "",
                                    );
                                    commentController.clear();
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                  }
                                }
                              },
                              child: (commentProvider.addcommentloading)
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: colorPrimary,
                                        strokeWidth: 1,
                                      ),
                                    )
                                  : FaIcon(
                                      FontAwesomeIcons.paperPlane,
                                      color: white,
                                      size: 25,
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCommentListData() {
    if (commentProvider.commentloading && !commentProvider.commentLoadmore) {
      return _commentShimmer();
    } else {
      if (commentProvider.commentList != null &&
          (commentProvider.commentList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          controller: commentListController,
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisAlignment: .start,
            children: [
              ListView.separated(
                separatorBuilder: (context, index) {
                  return index == (commentProvider.commentList?.length ?? 0) - 1
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
                          child: Utils.buildGradLine(),
                        );
                },
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: commentProvider.commentList?.length ?? 0,
                itemBuilder: (BuildContext ctx, index) {
                  final comment = commentProvider.commentList?[index];

                  final isTarget = widget.initialCommentId?.toString() ==
                      comment?.id?.toString();
                  _commentKeys.putIfAbsent(index, GlobalKey.new);
                  return AnimatedContainer(
                    key: _commentKeys[index],
                    duration: const Duration(milliseconds: 350),
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
                    decoration: BoxDecoration(
                      color: isTarget
                          ? colorPrimary.withValues(alpha: .16)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: isTarget
                          ? Border.all(color: colorPrimary, width: 1)
                          : null,
                    ),
                    child: _buildCommentList(
                      deleteComment: () async {
                        if (Utils.checkLoginUser(context)) {
                          await commentProvider.getDeleteComment(
                            commentid: comment?.id.toString() ?? "",
                            index: index,
                            commentType: widget.commentType,
                            postion: widget.index,
                            contentList: widget.contentList,
                          );
                        }
                      },
                      replayComment: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                        final replayProvider =
                            Provider.of<CommentReplayProvider>(
                              context,
                              listen: false,
                            );

                        replayProvider.clearProvider();

                        replayCommentBottomSheet(
                          index,
                          widget.conetentId,
                          comment?.id.toString() ?? "",
                          comment?.image.toString() ?? "",
                          comment?.fullName.toString() ?? "",
                          comment?.comment.toString() ?? "",
                        );
                      },
                      commentIndex: index,
                    ),
                  );
                },
              ),
              if (commentProvider.commentloading)
                Utils.pageLoader(context)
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

  Widget _buildCommentList({
    required VoidCallback deleteComment,
    required VoidCallback replayComment,
    required int commentIndex,
  }) {
    return Column(
      crossAxisAlignment: .start,
      mainAxisAlignment: .start,
      children: [
        Row(
          crossAxisAlignment: .center,
          mainAxisAlignment: .start,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: .center,
                mainAxisAlignment: .start,
                children: [
                  kIsWeb
                      ? MyNetworkImage(
                          width: 35,
                          height: 35,
                          radius: 200,
                          imagePath:
                              commentProvider.commentList?[commentIndex].image
                                  .toString() ??
                              "",
                          fit: BoxFit.fill,
                        )
                      : Utils.gradientBorder(
                          width: 35,
                          height: 35,
                          radius: 200,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: MyNetworkImage(
                              width: 35,
                              height: 35,
                              radius: 200,
                              imagePath:
                                  commentProvider
                                      .commentList?[commentIndex]
                                      .image
                                      .toString() ??
                                  "",
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                  const SizedBox(width: 10),
                  Flexible(
                    fit: FlexFit.loose,
                    child: MyText(
                      color: white,
                      text:
                          commentProvider.commentList?[commentIndex].userName
                              .toString() ??
                          "",
                      fontsizeNormal: Dimens.textTitle,
                      fontwaight: FontWeight.w500,
                      multilanguage: false,
                      maxline: 1,
                      overflow: TextOverflow.ellipsis,
                      textalign: TextAlign.center,
                      fontstyle: FontStyle.normal,
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (commentProvider.commentList?[commentIndex].isVerfied == 1)
                    const Icon(Icons.verified, color: blue, size: 14),
                  const SizedBox(width: 6),
                  MyText(
                    color: white,
                    text: Utils.timeAgoCustom(
                      DateTime.parse(
                        commentProvider.commentList?[commentIndex].updatedAt
                                .toString() ??
                            "",
                      ),
                    ),
                    fontsizeNormal: Dimens.textMedium,
                    fontwaight: FontWeight.w500,
                    multilanguage: false,
                    maxline: 1,
                    overflow: TextOverflow.ellipsis,
                    textalign: TextAlign.center,
                    fontstyle: FontStyle.normal,
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        ReadMoreText(
          commentProvider.commentList?[commentIndex].comment.toString() ?? "",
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
          trimCollapsedText: 'More',
          trimExpandedText: "Less",
          trimMode: TrimMode.Line,
          trimLines: 2,
        ),

        /* Replay comment button */
        SizedBox(height: 10),
        Row(
          crossAxisAlignment: .center,
          mainAxisAlignment: .start,
          spacing: 20,
          children: [
            Flexible(
              fit: FlexFit.loose,
              child: InkWell(
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                highlightColor: transparent,
                onTap: replayComment,
                child: commentProvider.commentList?[commentIndex].isReply != 0
                    ? Row(
                        children: [
                          MyText(
                            color: gray,
                            text: "replay",
                            fontsizeNormal: Dimens.textMedium,
                            fontwaight: FontWeight.w400,
                            multilanguage: true,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            textalign: TextAlign.center,
                            fontstyle: FontStyle.normal,
                          ),
                          SizedBox(width: 5),
                          MyText(
                            color: gray,
                            text: Utils.kmbGenerator(
                              int.parse(
                                commentProvider
                                        .commentList?[commentIndex]
                                        .totalReply
                                        .toString() ??
                                    "",
                              ),
                            ),
                            fontsizeNormal: Dimens.textMedium,
                            fontwaight: FontWeight.w400,
                            multilanguage: false,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            textalign: TextAlign.center,
                            fontstyle: FontStyle.normal,
                          ),
                          SizedBox(width: 5),
                          MyText(
                            color: gray,
                            text: "comments",
                            fontsizeNormal: Dimens.textMedium,
                            fontwaight: FontWeight.w400,
                            multilanguage: true,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            textalign: TextAlign.center,
                            fontstyle: FontStyle.normal,
                          ),
                        ],
                      )
                    : MyText(
                        color: gray,
                        text: "replay",
                        fontsizeNormal: Dimens.textMedium,
                        fontwaight: FontWeight.w400,
                        multilanguage: true,
                        maxline: 1,
                        overflow: TextOverflow.ellipsis,
                        textalign: TextAlign.center,
                        fontstyle: FontStyle.normal,
                      ),
              ),
            ),
            (commentProvider.commentList?[commentIndex].userId.toString() ==
                    Constant.userID)
                ? (commentProvider.deletecommentLoading &&
                          commentProvider.deleteItemIndex == commentIndex)
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: colorPrimary,
                            strokeWidth: 1,
                          ),
                        )
                      : InkWell(
                          onTap: deleteComment,
                          child: Icon(
                            Icons.delete,
                            size: 20,
                            color: colorPrimary,
                          ),
                        )
                : const SizedBox.shrink(),
          ],
        ),
      ],
    );
  }

  /* Replay comment user name show */

  Widget _buildCommentUI() {
    return AnimatedContainer(
      duration: Duration(milliseconds: 600),
      width: MediaQuery.sizeOf(context).width,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      decoration: BoxDecoration(
        color: transparent,
        border: Border.all(width: 1, color: gray, style: BorderStyle.solid),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      child: Row(
        crossAxisAlignment: .center,
        mainAxisAlignment: .spaceBetween,
        children: [
          Expanded(
            child: MyText(
              color: white,
              text:
                  "${Locales.string(context, "replay_to")} ${commentProvider.isReplayCommetUserName}",
              fontsizeNormal: Dimens.textMedium,
              fontwaight: FontWeight.w500,
              multilanguage: false,
              maxline: 1,
              overflow: TextOverflow.ellipsis,
              textalign: TextAlign.left,
              fontstyle: FontStyle.normal,
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(5),
            onTap: () {
              commentProvider.setReplayComment(0, "");
              commentController.clear();

              FocusManager.instance.primaryFocus?.unfocus();
            },
            child: const Icon(Icons.close, color: white, size: 20),
          ),
        ],
      ),
    );
  }

  // Replay Comment
  void replayCommentBottomSheet(
    int index,
    videoid,
    commentid,
    commentUserImage,
    commentUsername,
    comment,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: colorPrimaryDark,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(5)),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      builder: (BuildContext context) {
        return buildReplayComment(
          index,
          videoid,
          commentid,
          commentUserImage,
          commentUsername,
          comment,
        );
      },
    );
  }

  Widget buildReplayComment(
    dynamic index,
    videoid,
    commentId,
    commentUserImage,
    commentUsername,
    comment,
  ) {
    return CommentReplayWidget(
      contentType: widget.contentType,
      commentId: commentId,
      index: index,
      videoid: videoid,
      commentUserImage: commentUserImage,
      commentUsername: commentUsername,
      commentType: widget.commentType,
      comment: comment,
    );
  }

  /* Comment shimmer */
  Widget _commentShimmer() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return ListTile(
          leading: CustomWidget.circular(height: 30, width: 30),
          title: CustomWidget.roundcorner(
            height: 10,
            width: MediaQuery.sizeOf(context).width * 0.6,
          ),
          subtitle: CustomWidget.roundcorner(
            height: 6,
            width: MediaQuery.sizeOf(context).width,
          ),
        );
      },
      separatorBuilder: (context, index) {
        return index == 10 - 1 ? SizedBox.shrink() : Utils.buildGradLine();
      },
      itemCount: 10,
    );
  }
}
