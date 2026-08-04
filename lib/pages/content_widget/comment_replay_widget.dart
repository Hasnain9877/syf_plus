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
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CommentReplayWidget extends StatefulWidget {
  final int? index;
  final String? commentId,
      videoid,
      commentUserImage,
      commentUsername,
      comment,
      commentType,
      contentType;
  const CommentReplayWidget({
    super.key,
    required this.contentType,
    required this.commentId,
    required this.commentType,
    required this.index,
    required this.videoid,
    required this.commentUserImage,
    required this.commentUsername,
    required this.comment,
  });

  @override
  State<CommentReplayWidget> createState() => _CommentReplayWidgetState();
}

class _CommentReplayWidgetState extends State<CommentReplayWidget> {
  late CommentReplayProvider replayProvider;
  final commentController = TextEditingController();
  ScrollController commentListController = ScrollController();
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
    super.initState();
    replayProvider = Provider.of<CommentReplayProvider>(context, listen: false);
    commentListController.addListener(_scrollListener);
    _fetchCommentNewData(0);
  }

  /* Comment Data */
  void _scrollListener() {
    if (!commentListController.hasClients) return;
    if (commentListController.offset >=
            commentListController.position.maxScrollExtent &&
        !commentListController.position.outOfRange &&
        (replayProvider.currentPageReplayComment ?? 0) <
            (replayProvider.totalPageReplayComment ?? 0)) {
      replayProvider.setReplayCommentLoadMore(false);
      _fetchCommentNewData(replayProvider.currentPageReplayComment ?? 0);
    }
  }

  Future<void> _fetchCommentNewData(int? nextPage) async {
    await replayProvider.getReplayComment(
      widget.commentId ?? "",
      (nextPage ?? 0) + 1,
      widget.commentType,
    );
  }

  @override
  Widget build(BuildContext context) {
    return buildReplayComment(
      widget.index,
      widget.videoid,
      widget.commentId,
      widget.commentUserImage,
      widget.commentUsername,
      widget.comment,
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
    return Consumer<CommentReplayProvider>(
      builder: (context, replayProvider, child) {
        return AnimatedPadding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          duration: const Duration(milliseconds: 100),
          curve: Curves.decelerate,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.75,
            margin: EdgeInsets.only(bottom: 10),
            width: MediaQuery.of(context).size.width,
            child: Column(
              mainAxisAlignment: .start,
              crossAxisAlignment: .start,
              spacing: 10,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Row(
                    crossAxisAlignment: .center,
                    children: [
                      Expanded(
                        child: MyText(
                          color: white,
                          text: "replay",
                          fontsizeNormal: Dimens.textTitle,
                          fontwaight: FontWeight.w500,
                          multilanguage: true,
                          maxline: 1,
                          overflow: TextOverflow.ellipsis,
                          textalign: TextAlign.left,
                          fontstyle: FontStyle.normal,
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(5),
                        onTap: () {
                          Navigator.pop(context);
                          commentController.clear();
                          replayProvider.clearProvider();
                          FocusManager.instance.primaryFocus?.unfocus();
                        },
                        child: const Icon(Icons.close, size: 20, color: white),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Row(
                    mainAxisAlignment: .start,
                    crossAxisAlignment: .center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(width: 1, color: white),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: MyNetworkImage(
                            imagePath: commentUserImage,
                            fit: BoxFit.fill,
                            width: 26,
                            height: 26,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: .start,
                        mainAxisAlignment: .center,
                        children: [
                          MyText(
                            color: white,
                            text: commentUsername,
                            fontsizeNormal: Dimens.textMedium,
                            fontwaight: FontWeight.w500,
                            multilanguage: false,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            textalign: TextAlign.center,
                            fontstyle: FontStyle.normal,
                          ),
                          const SizedBox(height: 5),
                          MyText(
                            color: white,
                            text: comment,
                            fontsizeNormal: Dimens.textSmall,
                            fontwaight: FontWeight.w400,
                            multilanguage: false,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            textalign: TextAlign.center,
                            fontstyle: FontStyle.normal,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Utils.buildGradLine(),
                Expanded(child: buildreplayCommentList()),
                Utils.buildGradLine(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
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
                                onFieldSubmitted: (value) async {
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
                                      final commentProvider =
                                          Provider.of<CommentProvider>(
                                            context,
                                            listen: false,
                                          );
                                      await replayProvider.getaddReplayComment(
                                        index,
                                        videoid,
                                        commentController.text,
                                        commentId,
                                        widget.commentType,
                                        widget.contentType,
                                      );

                                      commentProvider.getComment(
                                        videoid,
                                        0,
                                        widget.commentType,
                                        widget.contentType,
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
                                  constraints: BoxConstraints(maxHeight: 40),
                                  contentPadding: EdgeInsets.only(
                                    left: 10,
                                    right: 6,
                                  ),
                                  hintText: "Replay Comments",
                                  hintStyle: GoogleFonts.inter(
                                    fontSize: Dimens.textMedium,
                                    fontWeight: FontWeight.w500,
                                    fontStyle: FontStyle.normal,
                                    color: white,
                                  ),
                                ),
                                style: GoogleFonts.inter(
                                  fontSize: Dimens.textMedium,
                                  fontWeight: FontWeight.w500,
                                  fontStyle: FontStyle.normal,
                                  color: white,
                                ),
                              ),
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(5),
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
                                    final commentProvider =
                                        Provider.of<CommentProvider>(
                                          context,
                                          listen: false,
                                        );
                                    await replayProvider.getaddReplayComment(
                                      index,
                                      videoid,
                                      commentController.text,
                                      commentId,
                                      widget.commentType,
                                      widget.contentType,
                                    );

                                    commentProvider.getComment(
                                      videoid,
                                      0,
                                      widget.commentType,
                                      widget.contentType,
                                    );
                                    commentController.clear();
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                  }
                                }
                              },
                              child: (replayProvider.addreplaycommentloading)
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
                                      size: 20,
                                      color: white,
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

  Widget buildreplayCommentList() {
    if (replayProvider.replaycommentloding &&
        !replayProvider.replayCommentloadmore) {
      return _commentShimmer();
    } else {
      return replayCommentList();
    }
  }

  Widget replayCommentList() {
    if (replayProvider.replaycommentList != null &&
        (replayProvider.replaycommentList?.length ?? 0) > 0) {
      return SingleChildScrollView(
        controller: commentListController,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        child: Column(
          mainAxisAlignment: .start,
          children: [
            ListView.separated(
              separatorBuilder: (context, index) {
                return index ==
                        (replayProvider.replaycommentList?.length ?? 0) - 1
                    ? SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(0, 20, 0, 20),
                        child: Utils.buildGradLine(),
                      );
              },
              scrollDirection: Axis.vertical,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: replayProvider.replaycommentList?.length ?? 0,
              itemBuilder: (BuildContext ctx, index) {
                return Row(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .start,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      padding: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(width: 1, color: white),
                        image: DecorationImage(
                          image: NetworkImage(
                            replayProvider.replaycommentList?[index].image
                                    .toString() ??
                                "",
                          ),
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        mainAxisAlignment: .center,
                        children: [
                          MyText(
                            color: white,
                            text:
                                replayProvider
                                    .replaycommentList?[index]
                                    .userName
                                    .toString() ??
                                "",
                            fontsizeNormal: Dimens.textMedium,
                            fontwaight: FontWeight.w500,
                            multilanguage: false,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            textalign: TextAlign.center,
                            fontstyle: FontStyle.normal,
                          ),
                          const SizedBox(height: 5),
                          MyText(
                            color: white,
                            text:
                                replayProvider.replaycommentList?[index].comment
                                    .toString() ??
                                "",
                            fontsizeNormal: Dimens.textSmall,
                            fontwaight: FontWeight.w400,
                            multilanguage: false,
                            maxline: 3,
                            overflow: TextOverflow.ellipsis,
                            textalign: TextAlign.left,
                            fontstyle: FontStyle.normal,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (replayProvider.replaycommentList?[index].userId
                            .toString() ==
                        Constant.userID)
                      if (replayProvider.deletecommentLoading &&
                          replayProvider.deleteItemIndex == index)
                        const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: colorPrimary,
                            strokeWidth: 1,
                          ),
                        )
                      else
                        InkWell(
                          onTap: () async {
                            final commentProvider =
                                Provider.of<CommentProvider>(
                                  context,
                                  listen: false,
                                );

                            if (Utils.checkLoginUser(context)) {
                              await replayProvider.getDeleteComment(
                                commentid:
                                    replayProvider.replaycommentList?[index].id
                                        .toString() ??
                                    "",
                                index: index,
                              );

                              await commentProvider.getComment(
                                widget.videoid ?? "",
                                0,
                                widget.commentType,
                                widget.contentType,
                              );
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(50),
                              color: colorPrimary,
                            ),
                            child: MyText(
                              color: white,
                              text: "delete",
                              fontsizeNormal: Dimens.textSmall,
                              fontwaight: FontWeight.w400,
                              multilanguage: true,
                              maxline: 3,
                              overflow: TextOverflow.ellipsis,
                              textalign: TextAlign.left,
                              fontstyle: FontStyle.normal,
                            ),
                          ),
                        ),
                  ],
                );
              },
            ),
            if (replayProvider.replayCommentloadmore)
              Container(
                height: 50,
                margin: const EdgeInsets.fromLTRB(5, 5, 5, 10),
                child: Utils.pageLoader(context),
              )
            else
              const SizedBox.shrink(),
          ],
        ),
      );
    } else {
      return NoData();
    }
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
