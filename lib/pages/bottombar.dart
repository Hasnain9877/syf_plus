import '../services/notification_router.dart';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:syfplus/pages/gallery_image_video.dart';
import 'package:syfplus/pages/login.dart';
import '../livestream/multiuserlive.dart';
import '../features/music/pages/music_home_page.dart';
import '../video/pages/video_home_page.dart';
// import 'package:autopay/main.dart' as autopay;
import '../provider/connectivity_provider.dart';
import '../webservice/apiservice.dart';
import '/feed/feeds.dart';
import '/main.dart';
import '/pages/bottombarpages/profile.dart';
import '../creator/create_hub_page.dart';
import '/provider/generalprovider.dart';
import '/provider/profileprovider.dart';
import '/utils/constant.dart';
import '/utils/sharedpre.dart';
import '/utils/utils.dart';
import '/widget/circularrevealclipper.dart';
import '/widget/myimage.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '/pages/bottombarpages/shorts.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';

import 'nointernet.dart';

/// Top-level helper so the Feed screen can reuse the same publish action
/// without duplicating any logic.
void showPublishBottomSheet(
  BuildContext context,
  ProfileProvider profileProvider,
) {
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
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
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
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(Icons.play_circle_outline_sharp, size: 20, color: white),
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
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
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
                  name: profileProvider.profileModel.result?[0].fullName ?? "",
                  userImage:
                      profileProvider.profileModel.result?[0].image ?? "",
                );
              },
              child: Row(
                spacing: 20,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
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

class Bottombar extends StatefulWidget {
  final int? bottomIndex;
  final String? userId, isAd;
  const Bottombar({
    super.key,
    this.bottomIndex,
    required this.userId,
    this.isAd,
  });

  @override
  State<Bottombar> createState() => BottombarState();
}

class BottombarState extends State<Bottombar> {
  SharedPre sharedPre = SharedPre();
  GeneralProvider generalProvider = GeneralProvider();
  late ConnectivityProvider connectivityProvider;
  ProfileProvider profileProvider = ProfileProvider();
  DateTime? currentBackPressTime;

  @override
  void initState() {
    super.initState();
    generalProvider = Provider.of<GeneralProvider>(context, listen: false);
    profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    connectivityProvider = Provider.of<ConnectivityProvider>(
      context,
      listen: false,
    );
    generalProvider.currentIndex = widget.bottomIndex ?? 0;
    deleteRooms();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      printLog("initState isOnline ===> ${connectivityProvider.isOnline}");
      /* Check Internet Connection */
      connectivityProvider.connectivity.onConnectivityChanged.listen((results) {
        printLog('connectivityResult length =====> ${results.length}');
        if (results.isNotEmpty) {
          printLog('connectivityResult name =======> ${results[0].name}');
          final hasConnection = results.any(
            (r) =>
                (r == ConnectivityResult.mobile) ||
                (r == ConnectivityResult.wifi) ||
                (r == ConnectivityResult.ethernet),
          );

          // --- OFFLINE ---
          if (!hasConnection) {
            if (!mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              Utils.pageRoute(const NoInternet(), 150),
              (Route<dynamic> route) => false,
            ).then((value) {
              if (!mounted) return;
              Navigator.push(context, Utils.pageRoute(const NoInternet(), 150));
            });
            return;
          }
        } else {
          printLog('connectivityResult =======> None');
        }
      });
      getData();
    });
    if (!kIsWeb) {
      OneSignal.Notifications.addClickListener(_handleNotificationOpened);
    }
  }

  Future<void> deleteRooms() async {
    try {
      if (Constant.userID != null && Constant.userID!.isNotEmpty) {
        ApiService().endLive(Constant.userID!);
        firestore.FirebaseFirestore.instance
            .collection('live_rooms')
            .where('hostId', isEqualTo: Constant.userID)
            .get()
            .then((snapshot) {
              if (snapshot.docs.isNotEmpty) {
                for (var doc in snapshot.docs) {
                  firestore.FirebaseFirestore.instance
                      .collection('live_rooms')
                      .doc(doc.id)
                      .delete();
                }
              }
            });
      }
    } catch (e) {
      debugPrint("Delete rooms error: $e");
    }
  }

  /* Notification CLICK START ************** */
  Future<void> _handleNotificationOpened(OSNotificationClickEvent result) async {
    await NotificationRouter.open(result.notification.additionalData);
  }
  /* **************** Notification CLICK END */

  Future<void> getData() async {
    pushNotification();
    if (Constant.userID != null) {
      await profileProvider.getprofile(context, Constant.userID);
    }
  }

  Future<void> pushNotification() async {
    try {
      if (!kIsWeb) {
        // String oneSignalAppId =
        //     await sharedPre.read(Constant.oneSignalAppIdKey) ?? "";
        OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
        await OneSignal.initialize(Constant.oneSignalAppIdKey);
        OneSignal.Notifications.requestPermission(true);
        OneSignal.Notifications.addPermissionObserver((state) {
          printLog("Has permission ==> $state");
        });
        OneSignal.User.pushSubscription.addObserver((state) {
          printLog(
            "pushSubscription state ==> ${state.current.jsonRepresentation()}",
          );
        });
        OneSignal.Notifications.addForegroundWillDisplayListener((event) {
          /// preventDefault to not display the notification
          event.preventDefault();
          // Do async work
          /// notification.display() to display after preventing default
          event.notification.display();
        });
      }
      /*  Push Notification Method OneSignal End */
    } catch (e) {
      log("OneSignal Noti Error: $e");
    }
  }

  void publishBottomSheet() {
    showPublishBottomSheet(context, profileProvider);
  }

  List<Widget> getWidgetOptions() {
    final int isAdValue = int.tryParse(widget.isAd ?? '') ?? 0;

    return [
      const Shorts(), // 1 - Reels
      const Feeds(), // 0 - Home
      // const NotificationPage(), // 2 - Notifications
      // const ChatPage(), // 3 - Messages
      // const Search(), // 4 - Search
      const VideoHomePage(),
      const MusicHomePage(),
      Profile(toUserId: widget.userId ?? "", isAd: isAdValue), // 5 - Profile
    ];
  }

  @override
  void dispose() {
    profileProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        onBackPressed(didPop);
      },
      child: Scaffold(
        backgroundColor: appbgcolor,
        body: Consumer<GeneralProvider>(
          builder: (context, generalProvider, child) {
            final widgetOptions = getWidgetOptions();
            return Center(
              child: widgetOptions.elementAt(generalProvider.currentIndex ?? 0),
            );
          },
        ),
        bottomNavigationBar: Consumer<GeneralProvider>(
          builder: (context, generalProvider, child) {
            return Column(
              mainAxisSize: .min,
              children: [
                // Utils.showBannerAd(context),
                BottomAppBar(
                  color: appbgcolor,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10.0, right: 10.0),
                      child: Row(
                        mainAxisAlignment: .spaceBetween,
                        crossAxisAlignment: .start,
                        spacing: 14,
                        children: [
                          bottomIcon(
                            isImage: true,
                            iconName: Icons.feed,
                            value: 0,
                            isSelected: generalProvider.currentIndex == 0,
                            onTap: () {
                              generalProvider.onItemTapped(context, 0);
                            },
                          ),
                          bottomIcon(
                            imagePath: 'feed_icon.png',
                            isImage: true,
                            imageHeight: 26,
                            value: 1,
                            isSelected: generalProvider.currentIndex == 1,
                          ),

                          bottomIcon(
                            iconName: Icons.add_rounded,
                            isIconChange: false,
                            value: 2,
                            isSelected: false,
                            iconSize: 34,
                            onTap: () {
                              if (Constant.userID == null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const Login(),
                                  ),
                                );
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const CreateHubPage(),
                                  ),
                                );
                              }
                            },
                          ),

                          bottomIcon(
                            imagePath: 'video_icon.png',
                            isImage: true,
                            value: 2,
                            imageHeight: 26,
                            isSelected: generalProvider.currentIndex == 2,
                          ),

                          bottomIcon(
                            imagePath: 'music_icon.png',
                            isImage: true,
                            imageHeight: 26,
                            value: 3,
                            isSelected: generalProvider.currentIndex == 3,
                          ),

                          /* Notification icon — index 2 */
                          // bottomIcon(
                          //   iconName: Icons.notifications_none_rounded,
                          //   isIconChange: false,
                          //   value: 2,
                          //   isSelected: generalProvider.currentIndex == 2,
                          // ),

                          // bottomIcon(
                          //   iconName: Icons.payments_outlined,
                          //   isIconChange: false,
                          //   value: 3,
                          //   isSelected: generalProvider.currentIndex == 3,
                          //   onTap: () {
                          //     Navigator.push(
                          //       context,
                          //       MaterialPageRoute(
                          //         builder: (context) =>
                          //             const EmbeddedAutoPayScreen(),
                          //       ),
                          //     );
                          //   },
                          // ),
                          /* Messages icon — index 3 */
                          // bottomIcon(
                          //   iconName: Icons.chat_bubble_outline_rounded,
                          //   isIconChange: false,
                          //   value: 3,
                          //   isSelected: generalProvider.currentIndex == 3,
                          // ),
                          // bottomIcon(
                          //   iconName: Icons.search,
                          //   isIconChange: true,
                          //   iconiyName: Gg.search,
                          //   value: 4,
                          //   isSelected: generalProvider.currentIndex == 4,
                          // ),
                          bottomIcon(
                            iconName: FontAwesomeIcons.user,
                            isProfile: true,
                            value: 4,
                            isSelected: generalProvider.currentIndex == 4,
                            onTap: () {
                              if (Constant.userID == null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const Login(),
                                  ),
                                );
                              } else {
                                generalProvider.onItemTapped(context, 4);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget bottomIcon({
    dynamic iconName,
    isIconChange,
    bool? isImage,
    bool? isProfile,
    String? imagePath,
    iconiyName,
    value,
    required bool isSelected,
    double iconSize = 24,
    Function()? onTap,
    double? imageHeight,
    double? imageWidth,
  }) {
    return InkWell(
      splashColor: transparent,
      focusColor: transparent,
      highlightColor: transparent,
      hoverColor: transparent,
      onTap:
          onTap ??
          () {
            generalProvider.onItemTapped(context, value);
          },
      child: Column(
        crossAxisAlignment: .center,
        mainAxisAlignment: .start,
        spacing: 6,
        children: [
          (isProfile == true)
              ? Container(
                  decoration: BoxDecoration(
                    color: transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 1,
                      color: blackFeed,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child:
                      (Constant.userID == null &&
                          (Constant.userID ?? "").isEmpty)
                      ? MyImage(
                          height: 24,
                          width: 24,
                          imagePath: 'ic_user.png',
                          color: white,
                          fit: BoxFit.cover,
                          radius: 0,
                        )
                      : MyNetworkImage(
                          height: 24,
                          width: 24,
                          radius: 200,
                          fit: BoxFit.cover,
                          imagePath: Constant.userImage ?? "",
                        ),
                )
              : (isImage == true)
              ? MyImage(
                  height: imageHeight ?? 32,
                  width: imageWidth ?? 32,
                  imagePath: imagePath ?? 'shorts.png',
                  color: white,
                  fit: BoxFit.fill,
                  radius: 0,
                  isAppicon: true,
                )
              : (isIconChange == true)
              ? Iconify(iconiyName, color: white, size: iconSize)
              : Icon(iconName, color: white, size: iconSize),
          if (isSelected) Container(height: 4, width: 4, color: colorPrimary),
        ],
      ),
    );
  }

  /* App Close dialog open */
  Future<void> onBackPressed(dynamic didPop) async {
    if (didPop) return;
    if (generalProvider.currentIndex == 0) {
      DateTime now = DateTime.now();
      if (currentBackPressTime == null ||
          now.difference(currentBackPressTime!) >
              const Duration(milliseconds: 200)) {
        currentBackPressTime = now;
        showExitDialog();
        return;
      }
    } else {
      generalProvider.onItemTapped(context, 0);
    }
  }

  void showExitDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 40,
            vertical: 24,
          ),
          backgroundColor: transparent, // Make background transparent
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              // Dialog box
              Container(
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                decoration: BoxDecoration(
                  color: colorPrimaryDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MyText(
                      text: "exit_app",
                      maxline: 2,
                      overflow: TextOverflow.ellipsis,
                      multilanguage: true,
                      fontsizeNormal: Dimens.textlargeBig,
                      color: white,
                      fontwaight: FontWeight.bold,
                    ),
                    const SizedBox(height: 10),
                    MyText(
                      text: "are_sure_exit",
                      maxline: 2,
                      overflow: TextOverflow.ellipsis,
                      multilanguage: true,
                      fontsizeNormal: Dimens.textTitle,
                      color: white,
                      fontwaight: FontWeight.w400,
                    ),
                    const SizedBox(height: 25),
                    Row(
                      mainAxisAlignment: .spaceEvenly,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: gray.withValues(alpha: .2),
                            foregroundColor: black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            }
                          },
                          child: MyText(
                            color: white,
                            text: "no",
                            multilanguage: true,
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textTitle,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            fontwaight: FontWeight.w600,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorPrimary,
                            foregroundColor: white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            }
                            SystemNavigator.pop();
                          },
                          child: MyText(
                            color: white,
                            text: "yes",
                            textalign: TextAlign.center,
                            fontsizeNormal: Dimens.textTitle,
                            multilanguage: true,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                            fontwaight: FontWeight.w600,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // App logo (half in, half out)
              Positioned(
                top: -50,
                child: ClipOval(
                  child: MyImage(
                    isAppicon: true,
                    radius: 40,
                    imagePath: 'appicon.png', // 👈 your app logo
                    fit: BoxFit.cover,
                    width: 100,
                    height: 100,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
