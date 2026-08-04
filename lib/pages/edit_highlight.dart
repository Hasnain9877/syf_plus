import '/model/user_highlight_content_model.dart';
import '/pages/bottombar.dart';
import '/provider/profileprovider.dart';
import '/provider/user_highlight_provider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/loadingoverlay.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';

class EditHighlight extends StatefulWidget {
  final String? highlightId, title;
  final List<ContentDatum> contentDataList;
  const EditHighlight({
    super.key,
    required this.highlightId,
    required this.title,
    required this.contentDataList,
  });

  @override
  State<EditHighlight> createState() => _EditHighlightState();
}

class _EditHighlightState extends State<EditHighlight> {
  final ScrollController _scrollController = ScrollController();
  TextEditingController titleController = TextEditingController();
  late UserHighlightProvider userHighlightProvider;
  late PageController _controller;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    userHighlightProvider = Provider.of<UserHighlightProvider>(
      context,
      listen: false,
    );
    _scrollController.addListener(_scrollListener);
    _controller = PageController(initialPage: 0);
    getApi(0);
    getData();
  }

  void getData() {
    titleController.text = widget.title ?? "";
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      userHighlightProvider.setEditSelectedContent(widget.contentDataList);
    });
  }

  void goNext() {
    _controller.animateToPage(
      1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );

    setState(() => _currentPage = 1);
  }

  void goBack() {
    if (_currentPage == 0) {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } else {
      _controller.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentPage = 0);
    }
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (userHighlightProvider.currentPage ?? 0) <
            (userHighlightProvider.totalPage ?? 0)) {
      userHighlightProvider.setLoadMore(true);
      getApi(userHighlightProvider.currentPage ?? 0);
    }
  }

  Future<void> getApi(int? nextPage) async {
    await userHighlightProvider.getUserContent((nextPage ?? 0) + 1);
  }

  @override
  void dispose() {
    _controller.dispose();
    titleController.dispose();
    userHighlightProvider.clearProvider();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(
        context,
        "edit_highlight",
        centerTitle: false,
        true,
      ),
      bottomNavigationBar: BottomAppBar(
        color: transparent,
        /* Upload Button */
        child: uploadButton(),
      ),
      body: Consumer<UserHighlightProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.topLeft,
                              child: MyText(
                                text: "edit_highlight",
                                multilanguage: true,
                                fontsizeNormal: Dimens.textBig,
                                fontstyle: FontStyle.normal,
                                fontwaight: FontWeight.bold,
                                textalign: TextAlign.left,
                                color: white,
                              ),
                            ),
                            SizedBox(height: 14),
                            _buildSelectItem(),
                            SizedBox(height: 20),
                            TextField(
                              controller: titleController,
                              showCursor: true,
                              autocorrect: true,
                              autofocus: false,
                              onTapOutside: (event) {
                                FocusManager.instance.primaryFocus?.unfocus();
                              },
                              cursorColor: colorPrimary,
                              style: Utils.googleFontStyle(
                                1,
                                Dimens.textTitle,
                                FontStyle.normal,
                                white,
                                FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                hintText: Locales.string(context, "highlights"),
                                hintStyle: Utils.googleFontStyle(
                                  1,
                                  Dimens.textTitle,
                                  FontStyle.normal,
                                  white,
                                  FontWeight.w400,
                                ),
                              ),
                            ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                      Utils.buildGradLine(),
                      SizedBox(height: 50),
                      buildData(),
                    ],
                  ),
                ),
              ),
              Utils.showBannerAd(context),
            ],
          );
        },
      ),
    );
  }
  /* select content show */

  Widget _buildSelectItem() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.zero,
      child: Row(
        spacing: 8,
        crossAxisAlignment: .start,
        mainAxisAlignment: .center,
        children: List.generate(userHighlightProvider.selectedList.length, (
          index,
        ) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              MyNetworkImage(
                imagePath: userHighlightProvider.selectedList[index].image,
                height: 180,
                width: 180,
                radius: 10,
                fit: BoxFit.cover,
              ),
              /* Check box show */
              Positioned(
                top: 2,
                right: 2,
                child: InkWell(
                  splashColor: transparent,
                  highlightColor: transparent,
                  hoverColor: transparent,
                  focusColor: transparent,
                  onTap: () {
                    userHighlightProvider.removeData(index);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: blackFeed.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 20, color: white),
                  ),
                ),
              ),
              if (userHighlightProvider.selectedList[index].contentType == "2")
                Positioned(
                  bottom: 8,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: blackFeed.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.play_arrow, size: 25, color: white),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget buildData() {
    if (userHighlightProvider.loading && !userHighlightProvider.loadMore) {
      return Utils.pageLoader(context);
    } else {
      if (userHighlightProvider.userFeedContentList != null &&
          (userHighlightProvider.userFeedContentList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          child: Row(
            mainAxisAlignment: .start,
            crossAxisAlignment: .start,
            spacing: 10,
            children: [
              _buildHighLight(),
              if (userHighlightProvider.loadMore)
                Utils.pageLoader(context)
              else
                SizedBox.shrink(),
            ],
          ),
        );
      } else {
        return const NoData();
      }
    }
  }

  Widget _buildHighLight() {
    return Container(
      constraints: BoxConstraints(maxHeight: 120),
      child: ListView.separated(
        itemBuilder: (context, index) {
          final contentList = userHighlightProvider.userFeedContentList?[index];
          return InkWell(
            splashColor: transparent,
            highlightColor: transparent,
            hoverColor: transparent,
            focusColor: transparent,
            onTap: () {
              userHighlightProvider.toggleSelect(
                id: contentList?.id.toString() ?? "",
                image: contentList?.image ?? "",
                contentType: contentList?.contentType.toString() ?? "",
              );
            },
            child: SizedBox(
              width: 120,
              child: Stack(
                children: [
                  MyNetworkImage(
                    imagePath: contentList?.image ?? "",
                    radius: 10,
                    fit: BoxFit.cover,
                    height: 120,
                    width: 120,
                  ),
                  /* Check box show */
                  Positioned(
                    top: 4,
                    right: 4,
                    child: InkWell(
                      splashColor: transparent,
                      highlightColor: transparent,
                      hoverColor: transparent,
                      focusColor: transparent,
                      onTap: () {
                        userHighlightProvider.toggleSelect(
                          id: contentList?.id.toString() ?? "",
                          image: contentList?.image ?? "",
                          contentType:
                              contentList?.contentType.toString() ?? "",
                        );
                      },
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 500),
                        height: 22,
                        width: 22,
                        decoration: BoxDecoration(
                          color:
                              (userHighlightProvider.isSelected(
                                contentList?.id.toString() ?? "",
                              ))
                              ? colorPrimary
                              : transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            width: 1,
                            color: white,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child:
                            userHighlightProvider.isSelected(
                              contentList?.id.toString() ?? "",
                            )
                            ? const Icon(Icons.check, size: 20, color: white)
                            : SizedBox.shrink(),
                      ),
                    ),
                  ),
                  if (contentList?.contentType == 2)
                    Positioned(
                      bottom: 2,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: blackFeed.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow,
                          size: 25,
                          color: white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
        separatorBuilder: (context, index) => SizedBox(width: 10),
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: userHighlightProvider.userFeedContentList?.length ?? 0,
      ),
    );
  }

  Widget uploadButton() {
    return Consumer<UserHighlightProvider>(
      builder: (context, uploadFeedProvider, child) {
        return InkWell(
          focusColor: transparent,
          hoverColor: transparent,
          highlightColor: transparent,
          splashColor: transparent,
          borderRadius: BorderRadius.circular(50),
          onTap: () async {
            if (titleController.text.isEmpty) {
              Utils.displaySuccessMotionToast(
                context,
                "info",
                'Please the description',
                false,
              );
            } else if ((uploadFeedProvider.selectedList).isEmpty) {
              Utils.displaySuccessMotionToast(
                context,
                "info",
                'Please Picked the image or video',
                false,
              );
            } else {
              uploadApi();
            }
          },
          child: Align(
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              width: uploadFeedProvider.isUpload
                  ? 100
                  : MediaQuery.of(context).size.width,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: colorPrimary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: uploadFeedProvider.isUpload
                  ? const CircularProgressIndicator(
                      color: white,
                      strokeWidth: 2,
                    )
                  : MyText(
                      color: white,
                      multilanguage: true,
                      text: "update",
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textTitle,
                      maxline: 1,
                      fontwaight: FontWeight.w700,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
            ),
          ),
        );
      },
    );
  }

  /* Upload api */
  Future<void> uploadApi() async {
    LoadingOverlay().show(context);
    try {
      await userHighlightProvider.updateHighlight(
        userHighlightProvider.selectedIdString,
        titleController.text,
        widget.highlightId ?? "",
      );
      if (!mounted) return;

      if (userHighlightProvider.successModel.status == 200) {
        LoadingOverlay().hide();

        Utils.displaySuccessMotionToast(
          context,
          "success",
          userHighlightProvider.successModel.message ?? "",
          false,
        );
        Utils.navigatePage(
          context,
          Bottombar(userId: Constant.userID ?? "", bottomIndex: 4, isAd: "0"),
          "",
        );

        /// 🔄 Refresh highlight list silently
        Provider.of<ProfileProvider>(
          context,
          listen: false,
        ).getUserHighlightContent(Constant.userID ?? "");
      } else {
        LoadingOverlay().hide();

        Utils.displaySuccessMotionToast(
          context,
          "error",
          userHighlightProvider.successModel.message ?? "",
          false,
        );
      }
    } catch (e) {
      LoadingOverlay().hide();

      Utils.displaySuccessMotionToast(
        context,
        "error",
        userHighlightProvider.successModel.message ?? "",
        false,
      );

      printLog(e.toString());
    }
  }
}
