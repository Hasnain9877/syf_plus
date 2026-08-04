import '/livestream/liveuserlistprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/gg.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

class LiveUserList extends StatefulWidget {
  const LiveUserList({super.key});

  @override
  State<LiveUserList> createState() => LiveUserListState();
}

class LiveUserListState extends State<LiveUserList> {
  late LiveUserListProvider liveUserListProvider;

  @override
  void initState() {
    super.initState();
    liveUserListProvider = Provider.of<LiveUserListProvider>(
      context,
      listen: false,
    );
    getProfileApi();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      liveUserListProvider.startListening();
    });
  }

  Future<void> getProfileApi() async {
    await liveUserListProvider.getprofile(Constant.userID);
  }

  @override
  void dispose() {
    liveUserListProvider.stopListening();
    liveUserListProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: transparent,
        leading: Utils.buildBackBtn(context),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: transparent,
          systemNavigationBarColor: transparent,
        ),
        surfaceTintColor: transparent,
        actions: [
          Container(
            height: 35,
            padding: const EdgeInsets.fromLTRB(10, 3, 10, 3),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorPrimary,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.live_tv_outlined, size: 20, color: white),
                const SizedBox(width: 5),
                MyText(
                  color: white,
                  multilanguage: true,
                  text: "live_streaming",
                  textalign: TextAlign.left,
                  fontsizeNormal: Dimens.textTitle,
                  maxline: 1,
                  fontwaight: FontWeight.bold,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Consumer<LiveUserListProvider>(
            builder: (context, liveuserlistprovider, child) {
              return InkWell(
                onTap: () {
                  if (Utils.checkLoginUser(context)) {
                    if (Constant.isFake == "1") {
                      Utils.displaySuccessMotionToast(
                        context,
                        "info",
                        "you don't live because fake user data ",
                        false,
                      );
                    } else {
                      if ((liveuserlistprovider.profileModel.result?.length ??
                              0) >
                          0) {
                        Utils.jumpToMultiLive(
                          context: context,
                          isHost: true,
                          userId: Constant.userID ?? "",
                          userImage:
                              liveUserListProvider
                                  .profileModel
                                  .result?[0]
                                  .image ??
                              "",
                          name:
                              liveUserListProvider
                                  .profileModel
                                  .result?[0]
                                  .fullName ??
                              "",
                          userName:
                              liveUserListProvider
                                  .profileModel
                                  .result?[0]
                                  .userName ??
                              "",
                        );
                      }
                    }
                  }
                },
                child: Container(
                  height: 35,
                  padding: const EdgeInsets.fromLTRB(12, 3, 12, 3),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Iconify(
                        Gg.live_photo,
                        size: 20,
                        color: colorPrimaryDark,
                      ),
                      const SizedBox(width: 5),
                      MyText(
                        color: colorPrimaryDark,
                        multilanguage: true,
                        text: "go_live",
                        textalign: TextAlign.center,
                        fontsizeNormal: Dimens.textTitle,
                        maxline: 1,
                        fontwaight: FontWeight.w600,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Consumer<LiveUserListProvider>(
        builder: (context, liveuserlistprovider, child) {
          if (liveuserlistprovider.loading &&
              liveuserlistprovider.liveUserList.isEmpty) {
            return Padding(
              padding: EdgeInsets.fromLTRB(14, 0, 14, 0),
              child: shimmer(),
            );
          }
          if (liveuserlistprovider.liveUserList.isEmpty) {
            return const NoData();
          }
          return buildLiveUserListItem();
        },
      ),
    );
  }

  Widget buildLiveUserListItem() {
    return AlignedGridView.count(
      crossAxisCount: 2,
      padding: EdgeInsets.all(16),
      itemCount: liveUserListProvider.liveUserList.length,
      mainAxisSpacing: 20,
      crossAxisSpacing: 20,
      itemBuilder: (context, index) {
        final userList = liveUserListProvider.liveUserList[index];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          focusColor: transparent,
          hoverColor: transparent,
          highlightColor: transparent,
          splashColor: transparent,
          onTap: () {
            if (Utils.checkLoginUser(context)) {
              if ((liveUserListProvider.profileModel.result?.length ?? 0) > 0) {
                Utils.jumpToMultiLive(
                  context: context,
                  isHost: false,
                  userId: Constant.userID ?? "",
                  videoUrl: Constant.fakeVideoUrl,
                  isFake: userList.isFake.toString(),
                  roomId: (userList.roomId.toString()),
                  userImage:
                      liveUserListProvider.profileModel.result?[0].image
                          .toString() ??
                      "",
                  name:
                      liveUserListProvider.profileModel.result?[0].fullName
                          .toString() ??
                      "",
                  userName:
                      liveUserListProvider.profileModel.result?[0].userName
                          .toString() ??
                      "",
                );
              }
            }
          },
          child: Stack(
            children: [
              Container(
                width: MediaQuery.sizeOf(context).width,
                padding: EdgeInsets.fromLTRB(20, 14, 20, 14),
                decoration: BoxDecoration(
                  color: transparent,
                  image: DecorationImage(
                    image: AssetImage('assets/images/live_bg.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  spacing: 10,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: MyNetworkImage(
                        width: 100,
                        height: 100,
                        imagePath: liveUserListProvider
                            .liveUserList[index]
                            .image
                            .toString(),
                        fit: BoxFit.cover,
                      ),
                    ),
                    IntrinsicWidth(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: white,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              fit: FlexFit.loose,
                              child: MyText(
                                color: colorPrimaryDark,
                                multilanguage: false,
                                text: (userList.fullName.toString()).isEmpty
                                    ? (userList.userName.toString())
                                    : userList.fullName.toString(),
                                textalign: TextAlign.left,
                                fontsizeNormal: Dimens.textSmall,
                                maxline: 1,
                                fontwaight: FontWeight.w500,
                                overflow: TextOverflow.ellipsis,
                                fontstyle: FontStyle.normal,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Icon(Icons.verified, size: 20, color: colorPrimary),
                          ],
                        ),
                      ),
                    ),
                    MyText(
                      color: white,
                      multilanguage: false,
                      text:
                          "${Utils.kmbGenerator(userList.totalView ?? 0)} ${Locales.string(context, "viewers")}",
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textSmall,
                      maxline: 1,
                      fontwaight: FontWeight.w700,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                    MyText(
                      color: white,
                      multilanguage: false,
                      text: "Hello my dear lovely friends, Good morning ",
                      textalign: TextAlign.left,
                      fontsizeNormal: Dimens.textSmall,
                      maxline: 2,
                      fontwaight: FontWeight.w700,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 10,
                left: 4,
                child: Lottie.asset(
                  "assets/images/lottie_wave_animation.json",
                  fit: BoxFit.cover,
                  height: 30,
                  width: 30,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget shimmer() {
    return ResponsiveGridList(
      minItemWidth: 140,
      maxItemsPerRow: 2,
      minItemsPerRow: 2,
      horizontalGridMargin: 0,
      verticalGridMargin: 10,
      verticalGridSpacing: 10,
      horizontalGridSpacing: 10,
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
      ),
      children: List.generate(10, (index) {
        return Stack(
          children: [
            Container(
              width: MediaQuery.sizeOf(context).width,
              padding: EdgeInsets.fromLTRB(20, 14, 20, 14),
              decoration: BoxDecoration(
                color: transparent,
                image: DecorationImage(
                  image: AssetImage('assets/images/live_bg.png'),
                  fit: BoxFit.fill,
                ),
              ),
              child: Column(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  CustomWidget.roundcorner(width: 100, height: 100),
                  IntrinsicWidth(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            fit: FlexFit.loose,
                            child: CustomWidget.roundcorner(
                              width: 100,
                              height: 10,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Icon(Icons.verified, size: 20, color: colorPrimary),
                        ],
                      ),
                    ),
                  ),
                  CustomWidget.roundcorner(width: 80, height: 10),
                  CustomWidget.roundcorner(width: 60, height: 10),
                ],
              ),
            ),
            Positioned(
              top: 10,
              left: 4,
              child: Lottie.asset(
                "assets/images/lottie_wave_animation.json",
                fit: BoxFit.cover,
                height: 30,
                width: 30,
              ),
            ),
          ],
        );
      }),
    );
  }
}
