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
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

class AddHighlight extends StatefulWidget {
  const AddHighlight({super.key});

  @override
  State<AddHighlight> createState() => _AddHighlightState();
}

class _AddHighlightState extends State<AddHighlight> {
  final ScrollController _scrollController = ScrollController();
  TextEditingController titleController = TextEditingController();
  late UserHighlightProvider userHighlightProvider;
  late PageController _controller;
  int _currentPage = 0;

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
    return Consumer<UserHighlightProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: appbgcolor,
          appBar: AppBar(
            elevation: 5,
            backgroundColor: appbgcolor,
            surfaceTintColor: transparent,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: transparent,
              systemNavigationBarColor: transparent,
            ),
            centerTitle: false,
            titleSpacing: 0,
            leading: InkWell(
              splashColor: transparent,
              focusColor: transparent,
              hoverColor: transparent,
              highlightColor: transparent,
              onTap: () {
                goBack();
              },
              child: const Icon(Icons.arrow_back, size: 20, color: white),
            ),
            title: MyText(
              text: _currentPage == 0
                  ? (userHighlightProvider.selectedList.isEmpty)
                        ? Locales.string(context, "add_to_highlight")
                        : "${userHighlightProvider.selectedList.length.toString()} ${Locales.string(context, "selected")}"
                  : Locales.string(context, "new_highlight"),
              multilanguage: false,
              fontsizeNormal: Dimens.textBig,
              fontstyle: FontStyle.normal,
              fontwaight: FontWeight.bold,
              textalign: TextAlign.center,
              color: white,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  if (_currentPage == 0) {
                    if (userHighlightProvider.selectedList.isNotEmpty) {
                      goNext();
                    }
                  } else {
                    /* Api call */
                    if (titleController.text.isEmpty) {
                      Utils.displaySuccessMotionToast(
                        context,
                        "error",
                        "highlight_desc",
                        true,
                      );
                    } else {
                      uploadApi();
                    }
                  }
                },
                child: MyText(
                  text: _currentPage == 0 ? "next" : "done",
                  multilanguage: true,
                  fontsizeNormal: Dimens.textBig,
                  fontstyle: FontStyle.normal,
                  fontwaight: FontWeight.bold,
                  textalign: TextAlign.center,
                  color: (userHighlightProvider.selectedList.isNotEmpty)
                      ? colorAccent
                      : gray,
                ),
              ),
              SizedBox(width: 14),
            ],
          ),
          body: Column(
            children: [
              Expanded(child: _buildPageViewData()),
              Utils.showBannerAd(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPageViewData() {
    return PageView.builder(
      controller: _controller,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return index == 0 ? buildData() : buildDone();
      },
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
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
          child: Column(
            children: [
              _buildHighLight(),
              if (userHighlightProvider.loadMore)
                Utils.pageLoader(context)
              else
                const SizedBox.shrink(),
            ],
          ),
        );
      } else {
        return const NoData();
      }
    }
  }

  Widget _buildHighLight() {
    return ResponsiveGridList(
      minItemWidth: 120,
      maxItemsPerRow: 3,
      minItemsPerRow: 1,
      horizontalGridMargin: 0,
      verticalGridMargin: 0,
      horizontalGridSpacing: 0,
      verticalGridSpacing: 0,
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
      ),
      children: List.generate(
        (userHighlightProvider.userFeedContentList?.length ?? 0) + 2,
        (index) {
          /// FIRST AND SECOND ITEM EMTY (LIKE INSTAGRAME APP)
          if (index == 0) {
            return Container(
              color: colorPrimaryDark,
              height: 200,
              width: MediaQuery.sizeOf(context).width,
            );
          }
          if (index == 1) {
            return Container(
              color: colorPrimaryDark,
              height: 200,
              width: MediaQuery.sizeOf(context).width,
            );
          }

          final contentList =
              userHighlightProvider.userFeedContentList?[index - 2];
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
            child: Stack(
              fit: StackFit.expand,
              children: [
                MyNetworkImage(
                  imagePath: contentList?.image ?? "",
                  radius: 0,
                  fit: BoxFit.cover,
                  height: 200,
                  width: MediaQuery.sizeOf(context).width,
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
                        contentType: contentList?.contentType.toString() ?? "",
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
                          : const SizedBox.shrink(),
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
          );
        },
      ),
    );
  }

  Widget buildDone() {
    return Column(
      crossAxisAlignment: .center,
      mainAxisAlignment: .center,
      spacing: 20,
      children: [
        Container(
          decoration: BoxDecoration(
            color: transparent,
            shape: BoxShape.circle,
            border: Border.all(
              width: 1,
              color: white,
              style: BorderStyle.solid,
            ),
          ),
          child: MyNetworkImage(
            imagePath: userHighlightProvider.selectedList[0].image,
            height: 150,
            width: 150,
            radius: 200,
            fit: BoxFit.cover,
          ),
        ),
        TextField(
          controller: titleController,
          showCursor: true,
          autocorrect: true,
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
      ],
    );
  }

  /* Upload api */
  Future<void> uploadApi() async {
    LoadingOverlay().show(context);
    try {
      await userHighlightProvider.addHighlight(
        userHighlightProvider.selectedIdString,
        titleController.text,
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
        Navigator.pop(context);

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
