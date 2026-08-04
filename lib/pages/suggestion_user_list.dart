import '/pages/bottombarpages/profile.dart';
import '/provider/suggestion_user_list_provider.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SuggestionUserList extends StatefulWidget {
  const SuggestionUserList({super.key});

  @override
  State<SuggestionUserList> createState() => _SuggestionUserListState();
}

class _SuggestionUserListState extends State<SuggestionUserList> {
  late SuggestionUserListProvider feedProvider;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    feedProvider = Provider.of<SuggestionUserListProvider>(
      context,
      listen: false,
    );

    _scrollController.addListener(_scrollListener);
    _fetchSuggestion(0);
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (feedProvider.currentSuggestionPage ?? 0) <
            (feedProvider.totalSuggestionPage ?? 0)) {
      feedProvider.setSuggestioLoadMore(true);
      _fetchSuggestion(feedProvider.currentSuggestionPage ?? 0);
    }
  }

  Future<void> _fetchSuggestion(int? nextPage) async {
    await feedProvider.getSuggestion((nextPage ?? 0) + 1);
  }

  @override
  void dispose() {
    _scrollController.dispose();

    _scrollController.removeListener(_scrollListener);
    feedProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(context, "suggested_for_you", true),
      body: Consumer<SuggestionUserListProvider>(
        builder: (context, feedprovider, child) {
          return Column(
            children: [
              Expanded(child: suggestedUserList()),
              Utils.showBannerAd(context),
            ],
          );
        },
      ),
    );
  }

  Widget suggestedUserList() {
    if (feedProvider.loadingSuggestion && !feedProvider.loadMoreSuggestion) {
      return Utils.pageLoader(context);
    } else {
      if (feedProvider.suggestionUserList != null &&
          (feedProvider.suggestionUserList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          clipBehavior: Clip.antiAlias,
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
          child: Column(
            crossAxisAlignment: .start,
            mainAxisAlignment: .start,
            spacing: 10,
            children: [
              _userList(),
              if (feedProvider.loadMoreSuggestion)
                SizedBox(height: 50, child: Utils.pageLoader(context))
              else
                const SizedBox.shrink(),
            ],
          ),
        );
      } else {
        return const SizedBox.shrink();
      }
    }
  }

  Widget _userList() {
    return ListView.separated(
      itemBuilder: (context, index) {
        final suggestionUserList = feedProvider.suggestionUserList?[index];
        return InkWell(
          splashColor: transparent,
          focusColor: transparent,
          highlightColor: transparent,
          hoverColor: transparent,
          onTap: () {
            Utils.navigatePage(
              context,
              Profile(
                toUserId: suggestionUserList?.id.toString() ?? "",
                isAd: 0,
              ),
              "2",
            );
          },
          child: Row(
            spacing: 16,
            mainAxisAlignment: .start,
            crossAxisAlignment: .center,
            children: [
              MyNetworkImage(
                radius: 200,
                imagePath: suggestionUserList?.image ?? "",
                height: 35,
                width: 35,
                fit: BoxFit.cover,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .start,
                  spacing: 2,
                  children: [
                    Row(
                      crossAxisAlignment: .center,
                      mainAxisAlignment: .start,
                      spacing: 4,
                      children: [
                        Flexible(
                          fit: FlexFit.loose,
                          child: MyText(
                            color: white,
                            multilanguage: false,
                            text: suggestionUserList?.userName ?? "",
                            textalign: TextAlign.left,
                            fontsizeNormal: Dimens.textMedium,
                            maxline: 1,
                            fontwaight: FontWeight.w500,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                        // if ((suggestionUserList?.isVerified ?? 0) == 1)
                        if ((suggestionUserList?.isVerified ?? 0) == 1)
                          const Icon(Icons.verified, size: 20, color: blue),
                      ],
                    ),
                    if ((suggestionUserList?.fullName ?? "").isNotEmpty)
                      MyText(
                        color: white,
                        multilanguage: false,
                        text: suggestionUserList?.fullName ?? "",
                        textalign: TextAlign.left,
                        fontsizeNormal: Dimens.textSmall,
                        maxline: 1,
                        fontwaight: FontWeight.w500,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                  ],
                ),
              ),
              _btn(
                onTap: () async {
                  if (Utils.checkLoginUser(context)) {
                    await feedProvider.getSuggestionFollowUnFollow(
                      index,
                      suggestionUserList?.id.toString(),
                    );
                  }
                },
                color: colorPrimary,
                title: (suggestionUserList?.isFollow ?? 0) == 0
                    ? "follow"
                    : "following",
              ),
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                highlightColor: transparent,
                hoverColor: transparent,
                onTap: () async {
                  if (Utils.checkLoginUser(context)) {
                    await feedProvider.getRemoveUser(
                      0,
                      index,
                      removeUserId: suggestionUserList?.id.toString() ?? "",
                    );
                  }
                },
                child: const Icon(Icons.close, size: 20, color: gray),
              ),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) {
        return index == ((feedProvider.suggestionUserList?.length ?? 0) - 1)
            ? const SizedBox.shrink()
            : SizedBox(height: 10);
      },
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: feedProvider.suggestionUserList?.length ?? 0,
    );
  }

  Widget _btn({
    required VoidCallback onTap,
    String? title,
    Color? color,
    Color? textColor,
  }) {
    return InkWell(
      focusColor: transparent,
      splashColor: transparent,
      highlightColor: transparent,
      hoverColor: transparent,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 2000),
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: MyText(
          color: textColor ?? white,
          multilanguage: true,
          text: title ?? "",
          textalign: TextAlign.center,
          fontsizeNormal: Dimens.textMedium,
          maxline: 1,
          fontwaight: FontWeight.w400,
          overflow: TextOverflow.ellipsis,
          fontstyle: FontStyle.normal,
        ),
      ),
    );
  }
}
