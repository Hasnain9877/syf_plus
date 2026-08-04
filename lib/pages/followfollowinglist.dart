import '../pages/content_widget/follow_unfollow_button.dart';

import '/model/chatmodel/chatrequestmodel.dart';
import '/pages/bottombar.dart';
import '/pages/bottombarpages/profile.dart';
import '/pages/message.dart';
import '/provider/chatprovider.dart';
import '/provider/followfollowinglistprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/firebaseconstant.dart';
import '/utils/utils.dart';
import '/widget/circularrevealclipper.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';

class FollowFollowingList extends StatefulWidget {
  final int tabIndex;
  final String? type, userId, name, fullName, profileImage;
  const FollowFollowingList({
    super.key,
    required this.tabIndex,
    required this.type,
    required this.userId,
    required this.name,
    required this.fullName,
    required this.profileImage,
  });

  @override
  State<FollowFollowingList> createState() => _FollowFollowingListState();
}

class _FollowFollowingListState extends State<FollowFollowingList>
    with TickerProviderStateMixin {
  late FollowFollowingListProvider followFollowingListProvider;
  late ChatProvider chatProvider;
  final ScrollController _scrollController = ScrollController();

  late PageController pageController;

  @override
  void initState() {
    super.initState();
    followFollowingListProvider = Provider.of<FollowFollowingListProvider>(
      context,
      listen: false,
    );
    chatProvider = Provider.of<ChatProvider>(context, listen: false);
    _scrollController.addListener(_scrollListener);
    pageController = PageController(initialPage: widget.tabIndex);
    followFollowingListProvider.position = widget.tabIndex;
    getApi();
  }

  void getApi() {
    followFollowingListProvider.clearContent();
    Future.wait([
      followFollowingListProvider.getprofile(widget.userId),
      if (widget.tabIndex == 0) _fetchFollow(0) else _fetchFollowing(0),
    ]);
  }

  /*  Pagination */
  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (followFollowingListProvider.currentPage ?? 0) <
            (followFollowingListProvider.totalPage ?? 0)) {
      followFollowingListProvider.setLoadMore(true);
      if (widget.tabIndex == 0 && followFollowingListProvider.position == 0) {
        _fetchFollow(followFollowingListProvider.currentPage ?? 0);
      } else {
        _fetchFollowing(followFollowingListProvider.currentPage ?? 0);
      }
    }
  }

  /* Reel Api */
  Future<void> _fetchFollow(int? nextPage) async {
    await followFollowingListProvider.getFollow(
      widget.userId ?? "",
      (nextPage ?? 0) + 1,
    );
  }

  Future<void> _fetchFollowing(int? nextPage) async {
    await followFollowingListProvider.getFollowing(
      widget.userId ?? "",
      (nextPage ?? 0) + 1,
    );
  }

  @override
  void dispose() {
    pageController.dispose();
    _scrollController.dispose();
    _scrollController.removeListener(_scrollListener);
    followFollowingListProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: _appBar(),
      body: Consumer<FollowFollowingListProvider>(
        builder: (context, followFollowingListProvider, child) {
          return DefaultTabController(
            length: 2,
            child: Column(
              crossAxisAlignment: .start,
              mainAxisAlignment: .start,
              spacing: 20,
              children: [
                _buildTab(),
                Expanded(child: buildPageView()),
                Utils.showBannerAd(context),
              ],
            ),
          );
        },
      ),
    );
  }

  AppBar _appBar() {
    return AppBar(
      elevation: 5,
      backgroundColor: appbgcolor,
      surfaceTintColor: transparent,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: transparent,
        systemNavigationBarColor: transparent,
      ),
      centerTitle: false,
      leading: Utils.buildBackBtn(context),
      title: Row(
        crossAxisAlignment: .center,
        mainAxisAlignment: .start,
        spacing: 4,
        children: [
          Flexible(
            fit: FlexFit.loose,
            child: MyText(
              color: white,
              multilanguage: false,
              text: widget.name ?? "",
              textalign: TextAlign.left,
              fontsizeNormal: Dimens.textBig,
              maxline: 1,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ),
          if (Constant.isVerified == "1")
            const Icon(Icons.verified, size: 20, color: blue),
        ],
      ),
    );
  }

  /* Tab */
  Widget _buildTab() {
    return Column(
      children: [
        TabBar(
          controller: TabController(
            length: 2,
            vsync: this,
            initialIndex: widget.tabIndex,
          ),
          onTap: (value) {
            followFollowingListProvider.changeTab(value);
            pageController.animateToPage(
              value,
              duration: const Duration(milliseconds: 300),
              curve: Curves.linear,
            );
          },
          tabs: List.generate(2, (index) {
            final icon = index == 0 ? "followers" : "following";
            final following =
                ((followFollowingListProvider.profileModel.result?.length ??
                        0) >
                    0)
                ? ((followFollowingListProvider
                          .profileModel
                          .result?[0]
                          .following
                          .toString() ??
                      ""))
                : "0";
            final followers =
                ((followFollowingListProvider.profileModel.result?.length ??
                        0) >
                    0)
                ? ((followFollowingListProvider
                          .profileModel
                          .result?[0]
                          .followers
                          .toString() ??
                      ""))
                : "0";
            final count = index == 0 ? followers : following;

            final color = followFollowingListProvider.position == index
                ? colorPrimary
                : white;
            return MyText(
              color: color,
              text:
                  "${Utils.kmbGenerator(int.tryParse(count) ?? 0)} ${Locales.string(context, icon)}",
              textalign: TextAlign.start,
              fontsizeNormal: Dimens.textMedium,
              multilanguage: false,
              maxline: 2,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            );
          }),
          dividerColor: transparent,
          indicatorColor: transparent,
        ),
        SizedBox(height: 10),
        AnimatedAlign(
          alignment: followFollowingListProvider.position == 1
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          duration: const Duration(milliseconds: 300),
          child: AnimatedContainer(
            duration: Duration(milliseconds: 600),
            height: 1,
            width: MediaQuery.sizeOf(context).width / 2,
            color: colorPrimary,
            margin: const EdgeInsets.symmetric(horizontal: 0),
          ),
        ),
      ],
    );
  }

  /* Tabbar view itam */
  Widget buildPageView() {
    return PageView(
      controller: pageController,
      onPageChanged: (value) async {
        followFollowingListProvider.changeTab(value);
        followFollowingListProvider.clearContent();

        if (value == 0) {
          _fetchFollow(0);
        } else {
          _fetchFollowing(0);
        }
      },
      children: [buildFollow(), buildFollowing()],
    );
  }

  Widget buildFollow() {
    if (followFollowingListProvider.loading &&
        !followFollowingListProvider.loadMore) {
      return _shimmer();
    } else {
      if (followFollowingListProvider.userList != null &&
          (followFollowingListProvider.userList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _buildFollowData(),
              if (followFollowingListProvider.loadMore)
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

  Widget _buildFollowData() {
    return ListView.separated(
      itemBuilder: (context, index) {
        final userList = followFollowingListProvider.userList?[index];
        return InkWell(
          key: ValueKey(userList?.id),
          splashColor: transparent,
          focusColor: transparent,
          highlightColor: transparent,
          hoverColor: transparent,
          onTap: () async {
            int type = (userList?.role.toString() == "1") ? 0 : 1;

            // 👉 Own profile
            if (Constant.userID == userList?.id.toString()) {
              Navigator.of(context).pushAndRemoveUntil(
                PageRouteBuilder(
                  pageBuilder: (_, _, _) => Bottombar(
                    userId: Constant.userID ?? "",
                    bottomIndex: 4,
                    isAd: type.toString(),
                  ),
                  transitionDuration: const Duration(milliseconds: 150),
                  transitionsBuilder: (_, animation, _, child) {
                    return ClipPath(
                      clipper: CircularRevealClipper(progress: animation.value),
                      child: child,
                    );
                  },
                ),
                (_) => false,
              );
            } else {
              // 👉 Other user profile
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Profile(
                    toUserId: userList?.id.toString() ?? "",
                    isAd: type,
                  ),
                ),
              );

              // 🔥 Rebuild list when coming back
              if (context.mounted) {
                followFollowingListProvider.providerNoti();
              }
            }
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Row(
              spacing: 16,
              mainAxisAlignment: .start,
              crossAxisAlignment: .center,
              children: [
                MyNetworkImage(
                  radius: 200,
                  imagePath: userList?.image ?? "",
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
                              text: userList?.userName ?? "",
                              textalign: TextAlign.left,
                              fontsizeNormal: Dimens.textMedium,
                              maxline: 1,
                              fontwaight: FontWeight.w500,
                              overflow: TextOverflow.ellipsis,
                              fontstyle: FontStyle.normal,
                            ),
                          ),
                          // if ((userList?.isVerified ?? 0) == 1)
                          if ((userList?.isVerified ?? 0) == 1)
                            const Icon(Icons.verified, size: 20, color: blue),
                        ],
                      ),
                      if ((userList?.fullName ?? "").isNotEmpty)
                        MyText(
                          color: white,
                          multilanguage: false,
                          text: userList?.fullName ?? "",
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
                if (Constant.userID != (userList?.id.toString() ?? ""))
                  FollowUnfollowButton(
                    channelType: true,
                    channelId: userList?.id.toString() ?? "",
                    dataList: userList,
                    followers: userList?.followers ?? 0,
                    isFollow: userList?.isFollow ?? 0,
                    uiType: "profile_follow",
                  ),
              ],
            ),
          ),
        );
      },
      separatorBuilder: (context, index) {
        return index ==
                ((followFollowingListProvider.userList?.length ?? 0) - 1)
            ? const SizedBox.shrink()
            : SizedBox(height: 10);
      },
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: followFollowingListProvider.userList?.length ?? 0,
    );
  }
  /* END */

  /* Following Data Started */

  Widget buildFollowing() {
    if (followFollowingListProvider.loading &&
        !followFollowingListProvider.loadMore) {
      return _shimmer();
    } else {
      if (followFollowingListProvider.userList != null &&
          (followFollowingListProvider.userList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _buildFollowingData(),
              if (followFollowingListProvider.loadMore)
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

  Widget _buildFollowingData() {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        return ListView.separated(
          itemBuilder: (context, index) {
            final userList = followFollowingListProvider.userList?[index];
            return InkWell(
              key: ValueKey(userList?.id),
              splashColor: transparent,
              focusColor: transparent,
              highlightColor: transparent,
              hoverColor: transparent,
              onTap: () async {
                int type = (userList?.role.toString() == "1") ? 0 : 1;

                // 👉 Own profile
                if (Constant.userID == userList?.id.toString()) {
                  Navigator.of(context).pushAndRemoveUntil(
                    PageRouteBuilder(
                      pageBuilder: (_, _, _) => Bottombar(
                        userId: Constant.userID ?? "",
                        bottomIndex: 4,
                        isAd: type.toString(),
                      ),
                      transitionDuration: const Duration(milliseconds: 150),
                      transitionsBuilder: (_, animation, _, child) {
                        return ClipPath(
                          clipper: CircularRevealClipper(
                            progress: animation.value,
                          ),
                          child: child,
                        );
                      },
                    ),
                    (_) => false,
                  );
                } else {
                  // 👉 Other user profile
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Profile(
                        toUserId: userList?.id.toString() ?? "",
                        isAd: type,
                      ),
                    ),
                  );

                  // 🔥 Rebuild list when coming back
                  if (context.mounted) {
                    followFollowingListProvider.providerNoti();
                  }
                }
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                child: Row(
                  spacing: 16,
                  mainAxisAlignment: .start,
                  crossAxisAlignment: .center,
                  children: [
                    MyNetworkImage(
                      radius: 200,
                      imagePath: userList?.image ?? "",
                      height: 35,
                      width: 35,
                      fit: BoxFit.cover,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        mainAxisAlignment: .start,
                        spacing: 10,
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
                                  text: userList?.userName ?? "",
                                  textalign: TextAlign.left,
                                  fontsizeNormal: Dimens.textMedium,
                                  maxline: 1,
                                  fontwaight: FontWeight.w500,
                                  overflow: TextOverflow.ellipsis,
                                  fontstyle: FontStyle.normal,
                                ),
                              ),
                              if ((userList?.isVerified ?? 0) == 1)
                                const Icon(
                                  Icons.verified,
                                  size: 20,
                                  color: blue,
                                ),
                            ],
                          ),
                          if ((userList?.fullName ?? "").isNotEmpty)
                            MyText(
                              color: white,
                              multilanguage: false,
                              text: userList?.fullName ?? "",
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
                    if (Constant.userID != (userList?.id.toString() ?? ""))
                      if ((userList?.role ?? 0) == 1)
                        _buildRequestButton(
                          toUserId: userList?.firebaseId ?? "",
                          userList: userList ?? [],
                        ),
                  ],
                ),
              ),
            );
          },
          separatorBuilder: (context, index) {
            return index ==
                    ((followFollowingListProvider.userList?.length ?? 0) - 1)
                ? const SizedBox.shrink()
                : SizedBox(height: 10);
          },
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: followFollowingListProvider.userList?.length ?? 0,
        );
      },
    );
  }

  Widget _buildRequestButton({required String? toUserId, required userList}) {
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

        // No request yet → show "Request" button
        if (myRequest == null) {
          return _btn(
            onTap: () async {
              if (Utils.checkLoginUser(context)) {
                if (toUserId != "" && (toUserId ?? "").isNotEmpty) {
                  await _sendRequest(toUserId);
                }
              }
            },
            color: black,
            title: "request",
          );
        }

        final status = myRequest.status ?? -1;
        printLog("My Request status $status");
        // ✅ Accepted → show "Message" button
        if (status == int.parse(FirestoreConstants.statusAccepted)) {
          return _btn(
            onTap: () {
              if (Utils.checkLoginUser(context)) {
                Utils.navigatePage(
                  context,
                  Message(
                    bioData: userList?.description ?? "",
                    profileImg: userList?.image ?? "",
                    toChatId: toUserId,
                    toUserName: userList?.fullName ?? "",
                    number: userList?.mobileNumber ?? "",
                  ),
                  "2",
                );
              }
            },
            color: colorPrimary,
            title: "message",
          );
        }

        // ⏳ Pending
        if (status == int.parse(FirestoreConstants.statusPending)) {
          // Current user SENT request → wait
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
              color: gray,
              textColor: colorPrimaryDark,
              title: "wait",
            );
          }

          // Current user RECEIVED request → accept/reject
          if (myRequest.receiverId == Constant.firebaseId) {
            return Row(
              children: [
                _btn(
                  onTap: () async {
                    if (Utils.checkLoginUser(context)) {
                      await chatProvider.updateChatRequestStatus(
                        fromUserId: myRequest.senderId ?? "",
                        toUserId: myRequest.receiverId ?? "",
                        status: FirestoreConstants.statusAccepted,
                      );
                    }
                  },
                  color: colorPrimary,
                  title: "accept",
                ),
                const SizedBox(width: 8),
                _btn(
                  onTap: () async {
                    if (Utils.checkLoginUser(context)) {
                      await chatProvider.updateChatRequestStatus(
                        fromUserId: myRequest.senderId ?? "",
                        toUserId: myRequest.receiverId ?? "",
                        status: FirestoreConstants.statusRejected,
                      );
                    }
                  },
                  color: gray,
                  textColor: colorPrimaryDark,
                  title: "reject",
                ),
              ],
            );
          }
        }

        // ❌ Rejected → allow resending
        return _btn(
          onTap: () async {
            if (Utils.checkLoginUser(context)) {
              if (toUserId == "" && (toUserId ?? "").isNotEmpty) {
                await _sendRequest(toUserId);
              }
            }
          },
          color: black,
          title: "request",
        );
      },
    );
  }

  Future<void> _sendRequest(String? toUSerId) async {
    if (toUSerId == Constant.firebaseId) {
      Utils.displaySuccessMotionToast(
        context,
        "info",
        "You can't request yourself!",
        false,
      );
      return;
    }
    printLog("My Current user $Constant.firebaseId");
    printLog("My to user $toUSerId");

    await chatProvider.sendChatRequest(
      fromUserId: Constant.firebaseId ?? "",
      toUserId: toUSerId ?? "",
      name: Constant.fullName ?? "",
      useremail: Constant.email ?? "",
      userimage: Constant.userImage ?? "",
      username: Constant.channelName ?? "",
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

  Widget _shimmer() {
    return ListView.separated(
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
          child: Row(
            spacing: 16,
            mainAxisAlignment: .start,
            crossAxisAlignment: .center,
            children: [
              CustomWidget.circular(height: 35, width: 35),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .start,
                  spacing: 10,
                  children: [
                    CustomWidget.roundcorner(
                      height: 10,
                      width: MediaQuery.sizeOf(context).width,
                    ),
                    CustomWidget.roundcorner(
                      height: 8,
                      width: MediaQuery.sizeOf(context).width,
                    ),
                  ],
                ),
              ),
              widget.type == "follow"
                  ? _btn(onTap: () {}, color: colorPrimary, title: "follow")
                  : _btn(onTap: () {}, color: black, title: "request"),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) {
        return index == (100 - 1)
            ? const SizedBox.shrink()
            : SizedBox(height: 10);
      },
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 100,
    );
  }
}
