import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:animations/animations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:gradient_glow_border/gradient_glow_border.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/carbon.dart';
import 'package:iconify_flutter/icons/ri.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'dart:math' as number;
import 'package:provider/provider.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:motion_toast/motion_toast.dart';
import '../pages/bottombar.dart';
import '../pages/commonpage.dart';
import '/pages/login.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/sharedpre.dart';
import '/widget/myimage.dart';
import '/widget/mytext.dart';
import '/feed/feedprovider.dart';
import '/feed/showpostcontent.dart';
import '/livestream/multiuserlive.dart';
import '/model/chatmodel/conversionmodel.dart';
import '/model/feedmodel.dart';
import '/model/userlistmodel.dart' as follow_model;
import '/webservice/apiservice.dart';
import '/pages/content_widget/comment_widget.dart';
import '/pages/content_widget/gift_send_widget.dart';
import '/pages/content_widget/report_reason_widget.dart';
import '/provider/chatprovider.dart';
import '/provider/gift_provider.dart';
import '/provider/profileprovider.dart';
import '/provider/searchprovider.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/widget/mynetworkimg.dart';
import '/widget/nodata.dart';
import 'adhelper.dart';

class _ShareRecipient {
  final String id;
  final String firebaseId;
  final String name;
  final String image;

  const _ShareRecipient({
    required this.id,
    required this.firebaseId,
    required this.name,
    required this.image,
  });
}

void printLog(String message) {
  if (kDebugMode) {
    return print(message);
  }
}

class Utils {
  static ProgressDialog? prDialog;

  static TextStyle googleFontStyle(
    int inter,
    double fontsize,
    FontStyle fontstyle,
    Color color,
    FontWeight fontwaight,
  ) {
    if (inter == 1) {
      return GoogleFonts.inter(
        fontSize: fontsize,
        fontStyle: fontstyle,
        color: color,
        fontWeight: fontwaight,
      );
    } else if (inter == 2) {
      return GoogleFonts.lobster(
        fontSize: fontsize,
        fontStyle: fontstyle,
        color: color,
        fontWeight: fontwaight,
      );
    } else if (inter == 3) {
      return GoogleFonts.rubik(
        fontSize: fontsize,
        fontStyle: fontstyle,
        color: color,
        fontWeight: fontwaight,
      );
    } else if (inter == 4) {
      return GoogleFonts.roboto(
        fontSize: fontsize,
        fontStyle: fontstyle,
        color: color,
        fontWeight: fontwaight,
      );
    } else {
      return GoogleFonts.poppins(
        fontSize: fontsize,
        fontStyle: fontstyle,
        color: color,
        fontWeight: fontwaight,
      );
    }
  }

  static BoxDecoration setBGWithBorder(
    Color colorBg,
    Color colorBorder,
    double radius,
    double borderWidth,
  ) {
    return BoxDecoration(
      color: colorBg,
      border: Border.all(color: colorBorder, width: borderWidth),
      borderRadius: BorderRadius.circular(radius),
      shape: BoxShape.rectangle,
    );
  }

  // Widget Page Loader
  static Widget pageLoader(BuildContext context) {
    return const Align(
      alignment: Alignment.center,
      child: CircularProgressIndicator(color: white),
    );
  }

  static Future<void> redirectToMainPage({
    required BuildContext context,
  }) async {
    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) =>
            Bottombar(userId: Constant.userID ?? ""),
      ),
      (Route<dynamic> route) => false,
    ).then((value) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (BuildContext context) =>
                Bottombar(userId: Constant.userID ?? ""),
          ),
        );
      }
    });
  }

  static BoxDecoration setGradientBGWithCenter(
    Color colorStart,
    Color colorCenter,
    Color colorEnd,
    double radius,
  ) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: <Color>[colorStart, colorCenter, colorEnd],
      ),
      borderRadius: BorderRadius.circular(radius),
      shape: BoxShape.rectangle,
    );
  }

  static BoxDecoration setGradTTBBGWithBorder(
    Color colorStart,
    Color colorEnd,
    Color borderColor,
    double radius,
    double border,
  ) {
    return BoxDecoration(
      border: Border.all(color: borderColor, width: border),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[colorStart, colorEnd],
      ),
      borderRadius: BorderRadius.circular(radius),
      shape: BoxShape.rectangle,
    );
  }

  // Global SnakBar
  static void showSnackbar(
    BuildContext context,
    String message,
    bool multilanguage,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        width: kIsWeb
            ? MediaQuery.of(context).size.width * 0.50
            : MediaQuery.of(context).size.width,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        backgroundColor: colorPrimary,
        content: MyText(
          text: message,
          multilanguage: multilanguage,
          fontsizeNormal: Dimens.textMedium,
          maxline: 3,
          overflow: TextOverflow.ellipsis,
          fontstyle: FontStyle.normal,
          fontwaight: FontWeight.w500,
          color: white,
          textalign: TextAlign.center,
        ),
      ),
    );
  }

  // Global Progress Dilog
  static void showProgress(BuildContext context) async {
    prDialog = ProgressDialog(context);
    prDialog = ProgressDialog(
      context,
      type: ProgressDialogType.normal,
      isDismissible: false,
      showLogs: false,
    );

    prDialog!.style(
      message: "Please Wait",
      borderRadius: 5,
      progressWidget: Container(
        padding: const EdgeInsets.all(8),
        child: const CircularProgressIndicator(),
      ),
      maxProgress: 100,
      progressTextStyle: const TextStyle(
        color: Colors.black,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      backgroundColor: white,
      insetAnimCurve: Curves.easeInOut,
      messageTextStyle: const TextStyle(
        color: black,
        fontSize: 14,
        fontWeight: FontWeight.normal,
      ),
    );

    await prDialog!.show();
  }

  void hideProgress(BuildContext context) async {
    prDialog = ProgressDialog(context);
    if (prDialog!.isShowing()) {
      prDialog!.hide();
    }
  }

  AppBar otherPageAppBar(
    BuildContext context,
    String title,
    bool multilanguage,
  ) {
    return AppBar(
      backgroundColor: appbgcolor,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: transparent,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: appbgcolor,
      ),
      elevation: 0,
      centerTitle: false,
      leading: InkWell(
        focusColor: transparent,
        highlightColor: transparent,
        hoverColor: transparent,
        splashColor: transparent,
        onTap: () {
          // Navigator.pop(context);
          Navigator.of(context).pop(false);
          printLog("Back Click");
        },
        child: Align(
          alignment: Alignment.center,
          child: Icon(Icons.arrow_back_ios_new_rounded, size: 25, color: white),
        ),
      ),
      title: MyText(
        color: white,
        multilanguage: multilanguage,
        text: title,
        textalign: TextAlign.center,
        fontsizeNormal: 16,
        maxline: 1,
        fontwaight: FontWeight.w600,
        overflow: TextOverflow.ellipsis,
        fontstyle: FontStyle.normal,
      ),
    );
  }

  static bool checkLoginUser(BuildContext context) {
    if (Constant.userID != null) {
      return true;
    }

    navigatePage(context, Login(), "2");

    return false;
  }
  /* Navigaton Screen */

  /* 1= pushReplacement.
2 = push,
3 = pushAndRemoveUntil */

  static void navigatePage(
    BuildContext context,
    Widget routePage,
    isPushReplacement,
  ) {
    if (isPushReplacement == "1") {
      // AdHelper.showFullscreenAd(context, Constant.interstialAdType, () {
      Navigator.of(context).pushReplacement(pageRoute(routePage, 250));
      // });
    } else if (isPushReplacement == "2") {
      // AdHelper.showFullscreenAd(context, Constant.interstialAdType, () {
      Navigator.of(context).push(pageRoute(routePage, 250));
      // });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // AdHelper.showFullscreenAd(context, Constant.interstialAdType, () {
        Navigator.of(
          context,
        ).pushAndRemoveUntil(pageRoute(routePage, 200), (route) => false);
        // });
      });
    }
  }

  static PageRouteBuilder pageRoute(Widget page, int durationMs) {
    return PageRouteBuilder(
      pageBuilder: (_, animation, secondaryAnimation) => page,
      transitionDuration: Duration(milliseconds: durationMs),
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        return FadeThroughTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
        );
      },
    );
  }

  /* Login screen ui */
  static Widget loginPageUi({
    required BuildContext context,
    double? bottomValue,
    required Widget child,
  }) {
    return Stack(
      children: [
        MyImage(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.sizeOf(context).height,
          imagePath: 'login_bg.png',
          fit: BoxFit.fill,
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: MediaQuery.sizeOf(context).height * 0.75,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  transparent.withValues(alpha: 0),
                  appbgcolor,
                  transparent.withValues(alpha: 1),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                tileMode: TileMode.mirror,
              ),
            ),
          ),
        ),
        /* UI */
        Positioned(
          bottom: bottomValue,
          left: 14,
          right: 14,
          child: SafeArea(
            child: Container(
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorPrimaryDark,
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                scrollDirection: Axis.vertical,
                child: child,
              ),
            ),
          ),
        ),

        /* Back Button */
        Positioned(
          top: 10,
          left: 10,
          child: InkWell(
            highlightColor: transparent,
            hoverColor: transparent,
            splashColor: transparent,
            focusColor: transparent,
            onTap: () {
              // Navigator.pop(context, false);
              Navigator.of(context).pop();
            },
            child: SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Container(
                  margin: EdgeInsets.all(10),
                  alignment: Alignment.center,
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: black,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /* Duration  */
  static String formatHourSecond(String duration) {
    final parts = duration.split(':');
    // final hour = parts[0].padLeft(2, '0');
    final minute = parts[1].padLeft(2, '0');
    final second = parts[2].split('.').first.padLeft(2, '0');

    return '$minute:$second';
  }

  static String dateConvert(String date, String format) {
    // Case 1: Input is a timestamp (e.g. 1761115226233)
    if (date is int || (RegExp(r'^\d+$').hasMatch(date))) {
      final timestamp = int.parse(date.toString());
      final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return DateFormat('hh:mm a').format(dateTime); // e.g. 07:30 PM
    } else {
      final DateTime now = DateTime.parse(date);
      final DateFormat formatter = DateFormat(format);
      return formatter.format(now);
    }
  }

  // KMB Text Generator Method
  static String kmbGenerator(int num) {
    if (num > 999 && num < 99999) {
      return "${(num / 1000).toStringAsFixed(1)} K";
    } else if (num > 99999 && num < 999999) {
      return "${(num / 1000).toStringAsFixed(0)} K";
    } else if (num > 999999 && num < 999999999) {
      return "${(num / 1000000).toStringAsFixed(1)} M";
    } else if (num > 999999999) {
      return "${(num / 1000000000).toStringAsFixed(1)} B";
    } else {
      return num.toString();
    }
  }

  static String timeAgoCustom(dynamic value) {
    DateTime? d;

    try {
      if (value is int) {
        d = DateTime.fromMillisecondsSinceEpoch(value, isUtc: true).toLocal();
      } else if (value is String) {
        String v = value.trim();

        if (RegExp(r'^\d+$').hasMatch(v)) {
          d = DateTime.fromMillisecondsSinceEpoch(
            int.parse(v),
            isUtc: true,
          ).toLocal();
        } else {
          v = v.replaceFirst(' ', 'T');

          if (!v.endsWith('Z') &&
              !v.contains('+') &&
              !RegExp(r'-\d{2}:\d{2}$').hasMatch(v)) {
            v = '${v}Z';
          }

          d = DateTime.parse(v).toLocal();
        }
      } else if (value is DateTime) {
        d = value.isUtc ? value.toLocal() : value;
      }
    } catch (e) {
      return "";
    }

    if (d == null) return "";

    DateTime now = DateTime.now();

    if (d.isAfter(now)) return "just now";

    Duration diff = now.difference(d);

    if (diff.inDays > 365) {
      int years = (diff.inDays / 365).floor();
      return "$years ${years == 1 ? "year" : "years"} ago";
    }
    if (diff.inDays > 30) {
      int months = (diff.inDays / 30).floor();
      return "$months ${months == 1 ? "month" : "months"} ago";
    }
    if (diff.inDays > 7) {
      int weeks = (diff.inDays / 7).floor();
      return "$weeks ${weeks == 1 ? "week" : "weeks"} ago";
    }
    if (diff.inDays > 0) {
      return DateFormat.E().add_jm().format(d);
    }
    if (diff.inHours > 0) {
      return "Today ${DateFormat('jm').format(d)}";
    }
    if (diff.inMinutes > 0) {
      return "${diff.inMinutes} ${diff.inMinutes == 1 ? "minute" : "minutes"} ago";
    }
    return "just now";
  }

  static String formatTime(double time) {
    Duration duration = Duration(milliseconds: time.round());
    duration.inHours;
    if (duration.inHours == 00) {
      return [
        duration.inMinutes,
        duration.inSeconds,
      ].map((seg) => seg.remainder(60).toString().padLeft(2, '0')).join(':');
    } else {
      return [
        duration.inHours,
        duration.inMinutes,
        duration.inSeconds,
      ].map((seg) => seg.remainder(60).toString().padLeft(2, '0')).join(':');
    }
  }

  static String generateRoomId() {
    // Create a random instance
    final random = Random();

    // Generate a random number or string
    int randomNumber = random.nextInt(
      1000000,
    ); // Generates a number between 0 and 999999

    // Combine with the "room_" prefix
    String roomId = "room_$randomNumber";

    return roomId;
  }

  static void jumpToMultiLive({
    required BuildContext context,
    required bool isHost,
    required String userId,
    String? isFake,
    String? videoUrl,
    String? userImage,
    String? userName,
    String? name,
    String? roomId,
  }) {
    final fullName = (name == null || name.isEmpty) ? (userName ?? '') : name;
    navigatePage(
      context,
      MultiUserLive(
        isFake: isFake ?? "",
        isHost: isHost,
        userID: userId,
        roomID: roomId ?? '',
        userImage: userImage ?? '',
        userName: fullName,
      ),
      '2',
    );
  }

  static void getCurrencySymbol() async {
    SharedPre sharedPref = SharedPre();
    Constant.currencySymbol = await sharedPref.read("currency_code") ?? "";
    printLog('Constant currencySymbol ==> ${Constant.currencySymbol}');
    Constant.currency = await sharedPref.read("currency") ?? "";
    printLog('Constant currency ==> ${Constant.currency}');
  }

  static Widget buildGradLine({Color? color, double? height}) {
    return Container(
      height: height ?? 3,
      width: double.infinity,
      decoration: BoxDecoration(color: color ?? blackFeed),
    );
  }

  static String generateRandomOrderID() {
    int getRandomNumber;
    String? finalOID;
    printLog("fixFourDigit =>>> ${Constant.fixFourDigit}");
    printLog("fixSixDigit =>>> ${Constant.fixSixDigit}");

    number.Random r = number.Random();
    int ran5thDigit = r.nextInt(9);
    printLog("Random ran5thDigit =>>> $ran5thDigit");

    int randomNumber = number.Random().nextInt(9999999);
    printLog("Random randomNumber =>>> $randomNumber");
    if (randomNumber < 0) {
      randomNumber = -randomNumber;
    }
    getRandomNumber = randomNumber;
    printLog("getRandomNumber =>>> $getRandomNumber");

    finalOID =
        "${Constant.fixFourDigit.toInt()}"
        "$ran5thDigit"
        "${Constant.fixSixDigit.toInt()}"
        "$getRandomNumber";
    printLog("finalOID =>>> $finalOID");

    return finalOID;
  }

  /* Icon  */
  static Widget iconWithCount({
    required VoidCallback onTap,
    required double size,
    required String iconPath,
    required bool showText,
    required Color iconColor,
    count,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      focusColor: transparent,
      splashColor: transparent,
      highlightColor: transparent,
      hoverColor: transparent,
      child: showText == true
          ? Row(
              mainAxisAlignment: .start,
              crossAxisAlignment: .center,
              spacing: 4,
              children: [
                Iconify(iconPath, color: iconColor, size: size),
                MyText(
                  color: white,
                  multilanguage: false,
                  text: count.toString(),
                  textalign: TextAlign.center,
                  fontsizeNormal: Dimens.textMedium,
                  maxline: 1,
                  fontwaight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ],
            )
          : Iconify(iconPath, color: white, size: size),
    );
  }

  static final Map<int, ValueNotifier<int>> pageNotifier = {};

  static Widget postContent({
    required int index,
    String? description,
    typeData,
    List<FeedContent>? feedListData,
  }) {
    return Consumer3<FeedProvider, ProfileProvider, SearchProvider>(
      builder: (context, fe, pro, sea, child) {
        final feedList = feedListData ?? [];
        final int contentLength = feedList.length;

        /// ensure notifier exists
        pageNotifier.putIfAbsent(index, () => ValueNotifier(0));

        void onPageChanged(int pageIndex) {
          /// prevent out of range
          if (pageIndex < 0 || pageIndex >= contentLength) return;

          pageNotifier[index]?.value = pageIndex;

          if (typeData == "feed") {
            fe.setChanges(pageIndex);
          } else if (typeData == "profile") {
            pro.setChanges(pageIndex);
          } else if (typeData == "search") {
            sea.setChanges(pageIndex);
          }

          VideoControllerManager.pauseAllExcept(index, pageIndex);
        }

        if (contentLength == 0) {
          return const SizedBox();
        }
        return Column(
          children: [
            Stack(
              children: [
                /// Swipe Area
                GestureDetector(
                  onHorizontalDragEnd: (details) {
                    final current = pageNotifier[index]?.value ?? 0;
                    final velocity = details.primaryVelocity ?? 0;

                    if (velocity < -200 && current < contentLength - 1) {
                      onPageChanged(current + 1); // next
                    } else if (velocity > 200 && current > 0) {
                      onPageChanged(current - 1); // previous
                    }
                  },

                  child: ValueListenableBuilder<int>(
                    valueListenable: pageNotifier[index]!,
                    builder: (context, pageIndex, _) {
                      /// clamp index safely
                      final safeIndex = pageIndex >= contentLength
                          ? contentLength - 1
                          : pageIndex;

                      final item = feedList[safeIndex];
                      return PageTransitionSwitcher(
                        duration: const Duration(milliseconds: 2000),
                        transitionBuilder:
                            (
                              Widget child,
                              Animation<double> animation,
                              Animation<double> secondaryAnimation,
                            ) {
                              return SharedAxisTransition(
                                animation: animation,
                                secondaryAnimation: secondaryAnimation,
                                fillColor: transparent,
                                transitionType:
                                    SharedAxisTransitionType.horizontal,
                                child: child,
                              );
                            },
                        child: KeyedSubtree(
                          key: ValueKey('page_${index}_$safeIndex'),
                          child: item.contentType == 1
                              ? MyNetworkImage(
                                  key: ValueKey('img_${index}_$safeIndex'),
                                  width: MediaQuery.of(context).size.width,
                                  // height: MediaQuery.of(context).size.height,
                                  radius: 0,
                                  fit: BoxFit.fitWidth,
                                  imagePath: item.image ?? '',
                                )
                              : SizedBox(
                                  width: double.infinity,
                                  height: 350,
                                  child: VideoPlayerWidget(
                                    key: ValueKey('vid_${index}_$safeIndex'),
                                    mainIndex: index,
                                    pagePos: safeIndex,
                                    imageUrl: item.image ?? "",
                                    videoUrl: item.video ?? "",
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                ),

                /// Count Indicator
                if (contentLength > 1)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: ValueListenableBuilder<int>(
                      valueListenable: pageNotifier[index]!,
                      builder: (context, value, _) {
                        final safeIndex = value >= contentLength
                            ? contentLength - 1
                            : value;

                        return Container(
                          padding: const EdgeInsets.symmetric(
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
                            text: "${safeIndex + 1}/$contentLength",
                            fontsizeNormal: Dimens.textSmall,
                            multilanguage: false,
                            textalign: TextAlign.center,
                            fontwaight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                  ),

                /// Fullscreen button
                // ValueListenableBuilder<int>(
                //   valueListenable: pageNotifier[index]!,
                //   builder: (context, value, child) {
                //     final safeIndex = value >= contentLength
                //         ? contentLength - 1
                //         : value;

                //     return Positioned(
                //       top: 10,
                //       left: 10,
                //       child: InkWell(
                //         onTap: () {
                //           Utils.navigatePage(
                //             context,
                //             ShowPostContent(
                //               type: typeData,
                //               clickPos: safeIndex,
                //               title: description ?? "",
                //               postContent: feedList,
                //             ),
                //             "2",
                //           );
                //         },
                //         child: Container(
                //           padding: const EdgeInsets.all(4),
                //           decoration: BoxDecoration(
                //             color: white.withValues(alpha: 0.5),
                //             shape: BoxShape.circle,
                //           ),
                //           child: const Icon(
                //             Icons.fullscreen,
                //             size: 20,
                //             color: black,
                //           ),
                //         ),
                //       ),
                //     );
                //   },
                // ),
              ],
            ),

            /// Dot Indicator
            if (contentLength > 1)
              ValueListenableBuilder<int>(
                valueListenable: pageNotifier[index]!,
                builder: (context, value, _) {
                  final safeIndex = value >= contentLength
                      ? contentLength - 1
                      : value;

                  return Row(
                    mainAxisAlignment: .center,
                    children: List.generate(contentLength, (position) {
                      final isActive = position == safeIndex;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        height: isActive ? 10 : 5,
                        width: isActive ? 10 : 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive ? blue : white,
                        ),
                      );
                    }),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  /* ads Content */
  static Widget adsContent({
    required int index,
    required BuildContext context,
    feedAdsList,
  }) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.35,
      width: MediaQuery.sizeOf(context).width,
      child: Stack(
        children: [
          (feedAdsList?[index].contentType == 1)
              ? MyNetworkImage(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.sizeOf(context).height,
                  radius: 0,
                  fit: BoxFit.cover,
                  imagePath: feedAdsList?[index].image.toString() ?? "",
                )
              : VideoPlayerWidget(
                  mainIndex: index,
                  pagePos: index,
                  fit: BoxFit.fill,
                  imageUrl: feedAdsList?[index].image ?? "",
                  videoUrl: feedAdsList?[index].video ?? "",
                ),

          /* Custome Button */
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: InkWell(
              splashColor: transparent,
              focusColor: transparent,
              highlightColor: transparent,
              hoverColor: transparent,
              onTap: () {
                if (feedAdsList?[index].redirectUrl != "" &&
                    (feedAdsList?[index].redirectUrl ?? "").isNotEmpty) {
                  Utils.navigatePage(
                    context,
                    Commonpage(
                      title: "",
                      url: feedAdsList?[index].redirectUrl ?? "",
                      multilanguage: false,
                    ),
                    "2",
                  );
                }
              },
              child: AnimatedContainer(
                padding: EdgeInsets.fromLTRB(10, 12, 10, 12),
                duration: Duration(milliseconds: 600),
                decoration: BoxDecoration(color: colorAccent),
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
                    Icon(Icons.arrow_forward_ios, color: white, size: 16),
                    SizedBox(width: 10),
                    InkWell(
                      splashColor: transparent,
                      highlightColor: transparent,
                      hoverColor: transparent,
                      focusColor: transparent,
                      onTap: () {
                        Utils.navigatePage(
                          context,
                          ShowPostContent(
                            clickPos: 0,
                            type: "ads",
                            contentType:
                                feedAdsList?[index].contentType.toString() ??
                                "",
                            image: feedAdsList?[index].image ?? "",
                            video: feedAdsList?[index].video ?? "",
                            title: feedAdsList?[index].title.toString() ?? "",
                            postContent: [],
                          ),
                          "2",
                        );
                      },
                      child: Icon(Icons.fullscreen, color: white, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /* Share message widget */
  static void showShareModelSheet({
    required BuildContext context,
    conversationFuture,
    String? contentId,
    contentType,
    url,
    messageType,
    name,
    videoThumb,
    dataIndex,
    contentList,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: blackFeed,
      showDragHandle: true,
      isDismissible: true,
      isScrollControlled: true,
      enableDrag: true,
      sheetAnimationStyle: AnimationStyle(
        curve: Curves.bounceInOut,
        duration: Duration(milliseconds: 500),
      ),
      builder: (context) {
        return Consumer<ChatProvider>(
          builder: (context, chatProvider, chile) {
            return SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.6,
              width: MediaQuery.sizeOf(context).width,
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: MyText(
                      color: white,
                      multilanguage: true,
                      text: "share",
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textMedium,
                      maxline: 1,
                      fontwaight: FontWeight.w400,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                  ),
                  SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        final shareText = _buildExternalShareText(
                          name: name,
                          url: url,
                          contentType: contentType,
                        );
                        await SharePlus.instance.share(
                          ShareParams(text: shareText),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: white.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.ios_share, color: white, size: 22),
                            SizedBox(width: 10),
                            Text(
                              'Share to WhatsApp, Facebook, Instagram, email & more',
                              style: TextStyle(
                                color: white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Send to followers and following',
                        style: TextStyle(
                          color: white.withValues(alpha: 0.85),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Expanded(
                    child: messageUserList(
                      url: url,
                      videoThumb: videoThumb,
                      futuerData: conversationFuture,
                    ),
                  ),
                  SizedBox(height: 20),
                  Utils.buildGradLine(
                    height: 0.5,
                    color: white.withValues(alpha: 0.3),
                  ),
                  SizedBox(height: 20),
                  SafeArea(
                    child: InkWell(
                      onTap: () async {
                        if (!context.mounted) return;

                        Navigator.pop(context);
                        /* Firebase send */
                        if (chatProvider.selectedList.isEmpty) {
                          return;
                        }
                        final selectedUserIds = chatProvider.selectedList
                            .map((item) => item.firebaseId ?? '')
                            .where((id) => id.isNotEmpty)
                            .toList();
                        printLog("My Firebase id $selectedUserIds");

                        if (selectedUserIds.isNotEmpty) {
                          await chatProvider.sendMessageToMultipleUsers(
                            content: url,
                            type: messageType,
                            currentUserId: Constant.firebaseId ?? "",
                            toUserIds: selectedUserIds,
                            videoThum: videoThumb,
                          );
                        }
                        if ((contentId?.toString().isNotEmpty ?? false) &&
                            (contentType?.toString().isNotEmpty ?? false)) {
                          await chatProvider.getShareContent(
                            chatProvider.selectedIdString,
                            contentType,
                            contentId,
                            dataIndex,
                            contentList,
                          );
                        }
                      },
                      child: AnimatedContainer(
                        width: MediaQuery.sizeOf(context).width,
                        duration: Duration(milliseconds: 1000),
                        padding: EdgeInsets.fromLTRB(14, 8, 14, 8),
                        margin: EdgeInsets.fromLTRB(14, 0, 14, 20),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colorAccent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: MyText(
                          color: white,
                          multilanguage: true,
                          text: "send",
                          textalign: TextAlign.center,
                          fontsizeNormal: Dimens.textMedium,
                          maxline: 1,
                          fontwaight: FontWeight.w400,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static String _buildExternalShareText({
    String? name,
    dynamic url,
    dynamic contentType,
  }) {
    final cleanUrl = url?.toString().trim() ?? '';
    final creator = (name?.trim().isNotEmpty ?? false) ? ' by $name' : '';
    final label = contentType?.toString() == 'live' ? 'live stream' : 'post';
    return cleanUrl.isEmpty
        ? 'Check out this $label$creator on Syf Plus.'
        : 'Check out this $label$creator on Syf Plus.\n$cleanUrl';
  }

  static Future<List<_ShareRecipient>> _loadShareRecipients(
    dynamic conversationFuture,
  ) async {
    final recipients = <String, _ShareRecipient>{};

    try {
      final conversations = await (conversationFuture as Future<List<ConversionModel>>);
      for (final conversation in conversations) {
        final user = conversation.chatUserModel;
        final firebaseId = user?.userid ?? '';
        final apiId = user?.id?.toString() ?? '';
        if (firebaseId.isEmpty || apiId.isEmpty) continue;
        recipients[firebaseId] = _ShareRecipient(
          id: apiId,
          firebaseId: firebaseId,
          name: (user?.name ?? '').isNotEmpty
              ? user!.name!
              : (user?.userName ?? ''),
          image: user?.photoUrl ?? '',
        );
      }
    } catch (_) {}

    final userId = Constant.userID?.toString() ?? '';
    if (userId.isNotEmpty) {
      try {
        final results = await Future.wait([
          ApiService().followListResponse(userId, 1),
          ApiService().followingListResponse(userId, 1),
        ]);
        for (final model in results) {
          for (final follow_model.Result user in model.result ?? <follow_model.Result>[]) {
            final firebaseId = user.firebaseId ?? '';
            final apiId = user.id?.toString() ?? '';
            if (firebaseId.isEmpty || apiId.isEmpty) continue;
            recipients[firebaseId] = _ShareRecipient(
              id: apiId,
              firebaseId: firebaseId,
              name: (user.fullName ?? '').isNotEmpty
                  ? user.fullName!
                  : (user.userName ?? ''),
              image: user.image ?? '',
            );
          }
        }
      } catch (_) {}
    }

    return recipients.values.toList();
  }

  static Widget messageUserList({String? url, videoThumb, futuerData}) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        return FutureBuilder<List<_ShareRecipient>>(
          future: _loadShareRecipients(futuerData),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return messageUserShimmer();
            }

            final users = snapshot.data ?? <_ShareRecipient>[];
            if (users.isEmpty) return NoData();

            return ResponsiveGridList(
              minItemWidth: 100,
              maxItemsPerRow: 3,
              minItemsPerRow: 3,
              horizontalGridMargin: 14,
              rowMainAxisAlignment: MainAxisAlignment.center,
              horizontalGridSpacing: 10,
              verticalGridMargin: 10,
              verticalGridSpacing: 14,
              listViewBuilderOptions: ListViewBuilderOptions(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: AlwaysScrollableScrollPhysics(),
              ),
              children: List.generate(users.length, (index) {
                final user = users[index];
                return InkWell(
                  splashColor: transparent,
                  focusColor: transparent,
                  highlightColor: transparent,
                  hoverColor: transparent,
                  onTap: () {
                    chatProvider.toggleSelect(
                      firId: user.firebaseId,
                      id: user.id,
                      url: url,
                    );
                  },
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          MyNetworkImage(
                            imagePath: user.image,
                            height: 68,
                            width: 68,
                            radius: 200,
                            fit: BoxFit.cover,
                          ),
                          if (chatProvider.isSelected(user.id))
                            Positioned(
                              bottom: -2,
                              right: -2,
                              child: Container(
                                height: 20,
                                width: 20,
                                decoration: BoxDecoration(
                                  color: colorAccent,
                                  shape: BoxShape.circle,
                                  border: Border.all(width: 1, color: black),
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size: 18,
                                  color: white,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      MyText(
                        color: white,
                        multilanguage: false,
                        text: user.name,
                        textalign: TextAlign.center,
                        fontsizeNormal: Dimens.textMedium,
                        maxline: 1,
                        fontwaight: FontWeight.w400,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ],
                  ),
                );
              }),
            );
          },
        );
      },
    );
  }

  static Widget messageUserShimmer() {
    return ResponsiveGridList(
      minItemWidth: 100,
      maxItemsPerRow: 3,
      minItemsPerRow: 3,
      horizontalGridMargin: 14,
      rowMainAxisAlignment: .center,
      horizontalGridSpacing: 10,
      verticalGridMargin: 10,
      verticalGridSpacing: 14,
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: AlwaysScrollableScrollPhysics(),
      ),
      children: List.generate(15, (index) {
        return Column(
          spacing: 2,
          children: [
            CustomWidget.circular(height: 68, width: 68),
            CustomWidget.roundcorner(height: 10, width: 68),
          ],
        );
      }),
    );
  }

  static AppBar myAppBarWithBack(
    BuildContext context,
    String appBarTitle,
    bool multilanguage, {
    bool? centerTitle,
    List<Widget>? actions,
  }) {
    return AppBar(
      elevation: 5,
      backgroundColor: appbgcolor,
      surfaceTintColor: transparent,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: transparent,
        systemNavigationBarColor: transparent,
      ),
      centerTitle: centerTitle ?? true,
      titleSpacing: 0,
      leading: InkWell(
        splashColor: transparent,
        focusColor: transparent,
        hoverColor: transparent,
        highlightColor: transparent,
        onTap: () {
          Navigator.pop(context);
        },
        child: Icon(Icons.arrow_back, size: 20, color: white),
      ),
      title: MyText(
        text: appBarTitle,
        multilanguage: multilanguage,
        fontsizeNormal: Dimens.textBig,
        fontstyle: FontStyle.normal,
        fontwaight: FontWeight.bold,
        textalign: TextAlign.center,
        color: white,
      ),
      actions: actions,
    );
  }

  static BoxDecoration setBackground(Color color, double radius) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      shape: BoxShape.rectangle,
    );
  }

  /* New Snkbar open */

  static void displaySuccessMotionToast(
    BuildContext context,
    String messageType,
    String message,
    bool multilanguage,
  ) {
    MotionToast toast;
    if (messageType == "success") {
      toast = MotionToast.success(
        animationType: AnimationType.slideInFromTop,
        animationCurve: Curves.easeInExpo,
        animationDuration: Duration(milliseconds: 400),
        title: MyText(
          text: "Success",
          multilanguage: false,
          fontsizeNormal: Dimens.textTitle,
          fontstyle: FontStyle.normal,
          fontwaight: FontWeight.w600,
          textalign: TextAlign.left,
          maxline: 1,
          color: colorPrimaryDark,
        ),
        description: MyText(
          text: message,
          multilanguage: multilanguage,
          maxline: 2,
          fontsizeNormal: Dimens.textSmall,
          fontstyle: FontStyle.normal,
          fontwaight: FontWeight.w400,
          textalign: TextAlign.left,
          color: colorPrimaryDark,
        ),
        dismissable: true,
        toastAlignment: Alignment.topCenter,
        opacity: 1,
      );
    } else if (messageType == "error") {
      toast = MotionToast.error(
        animationType: AnimationType.slideInFromRight,
        animationCurve: Curves.easeInExpo,
        animationDuration: Duration(milliseconds: 400),
        title: MyText(
          text: "Error",
          multilanguage: false,
          fontsizeNormal: Dimens.textTitle,
          fontstyle: FontStyle.normal,
          fontwaight: FontWeight.w600,
          textalign: TextAlign.left,
          maxline: 1,
          color: white,
        ),
        description: MyText(
          text: message,
          multilanguage: multilanguage,
          maxline: 2,
          fontsizeNormal: Dimens.textSmall,
          fontstyle: FontStyle.normal,
          fontwaight: FontWeight.w400,
          textalign: TextAlign.left,
          color: white,
        ),
        dismissable: true,
        toastAlignment: Alignment.topCenter,
        opacity: 1,
      );
    } else {
      toast = MotionToast.info(
        animationType: AnimationType.slideInFromRight,
        animationCurve: Curves.bounceInOut,
        animationDuration: Duration(milliseconds: 400),
        title: MyText(
          text: "Info",
          multilanguage: false,
          fontsizeNormal: Dimens.textTitle,
          fontstyle: FontStyle.normal,
          fontwaight: FontWeight.w600,
          textalign: TextAlign.left,
          maxline: 1,
          color: white,
        ),
        description: MyText(
          text: message,
          multilanguage: multilanguage,
          maxline: 2,
          fontsizeNormal: Dimens.textSmall,
          fontstyle: FontStyle.normal,
          fontwaight: FontWeight.w400,
          textalign: TextAlign.left,
          color: white,
        ),
        dismissable: true,
        toastAlignment: Alignment.topCenter,
        opacity: 1,
      );
    }

    toast.show(context);
  }
  /* Gift Widget show */

  static void moreBottomSheet({
    required BuildContext context,
    required int shortIndex,
    String? toUserId,
    contentType,
    contentId,
  }) {
    showModalBottomSheet(
      elevation: 0,
      backgroundColor: lightBlack,
      showDragHandle: true,
      isScrollControlled: true,
      context: context,
      builder: (context) {
        return SizedBox(
          width: MediaQuery.sizeOf(context).width,
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: GiftSendWidget(
            index: shortIndex,
            contentId: contentId,
            contentType: contentType,
            toUserId: toUserId,
          ),
        );
      },
    );
  }

  /* Frieds images */
  static Widget friendsImage({String? friendsLike, String? friendsImages}) {
    if (friendsImages == null || friendsImages.isEmpty) {
      return const SizedBox.shrink();
    }

    List<String> friend = friendsImages.split(",");

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: .center,
        mainAxisAlignment: .start,
        children: [
          SizedBox(
            height: 35,
            width: (friend.length > 3)
                ? 65
                : (friend.length < 2)
                ? 32
                : 50,
            child: Stack(
              children: List.generate((friend.length > 3) ? 3 : friend.length, (
                index,
              ) {
                return Positioned(
                  left: index * 18,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: MyNetworkImage(
                      height: 28,
                      width: 28,
                      radius: 200,
                      imagePath: friend[index],
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: MyText(
              color: white,
              multilanguage: false,
              text:
                  "Liked by your friend and ${Utils.kmbGenerator(int.tryParse(friendsLike ?? "") ?? 0)} others",
              textalign: TextAlign.left,
              fontsizeNormal: Dimens.textMedium,
              maxline: 1,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /* Frieds images */
  static Widget userFriendsImage({dynamic image, followerCount}) {
    dynamic friendsImage;

    friendsImage = image?.split(",");
    if ((image ?? "").isEmpty) {
      return SizedBox.shrink();
    } else {
      return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(
          crossAxisAlignment: .center,
          mainAxisAlignment: .start,
          children: [
            SizedBox(
              height: 35,
              width: (friendsImage?.length ?? 0) > 3
                  ? 65
                  : (friendsImage?.length ?? 0) < 2
                  ? 32
                  : 50,
              child: Stack(
                children: List.generate(
                  (friendsImage?.length ?? 0) > 3
                      ? 3
                      : (friendsImage?.length ?? 0),
                  (index) {
                    return Positioned(
                      left: index * 18,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: MyNetworkImage(
                          height: 28,
                          width: 28,
                          radius: 200,
                          imagePath: friendsImage?[index],
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MyText(
                color: white,
                multilanguage: false,
                text:
                    "Followed by your friend ${Utils.kmbGenerator(followerCount)} others",
                textalign: TextAlign.left,
                fontsizeNormal: Dimens.textMedium,
                maxline: 2,
                fontwaight: FontWeight.w500,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }
  }

  /* Show Gift  */
  static Widget showGift({required int index}) {
    return Consumer<GiftProvider>(
      builder: (context, giftProvider, child) {
        final url = (giftProvider.giftIndex == index)
            ? giftProvider.giftShow
            : null;
        if (url == null || url.isEmpty) {
          return SizedBox.shrink();
        } else {
          return GestureDetector(
            onTap: () {
              giftProvider.hideGiftNow();
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: MyNetworkImage(
                imagePath: giftProvider.giftShow ?? "",
                height: 200,
                width: 200,
                fit: BoxFit.fill,
              ),
            ),
          );
        }
      },
    );
  }

  /* Comment Widget show */

  static void commentSheet({
    required BuildContext context,
    required int index,
    required videoid,
    required commentType,
    String? contentType,
    shortVideoList,
    String? initialCommentId,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: appbgcolor,
      builder: (context) {
        return CommentWidget(
          contentType: contentType,
          contentList: shortVideoList ?? [],
          conetentId: videoid,
          commentType: commentType ?? "",
          index: index,
          initialCommentId: initialCommentId,
        );
      },
    );
  }

  static String getChallengeStatusTitle(int status) {
    switch (status) {
      case 0:
        return "upcoming_challenge";
      case 1:
        return "active";
      case 2:
        return "results_under_review";
      case 3:
        return "finish";
      default:
        return "upcoming_challenge";
    }
  }

  static Color getChallengeStatusColor(int status) {
    switch (status) {
      case 0:
        return gray;
      case 1:
        return green;
      case 2:
        return blue;
      case 3:
        return colorPrimary;
      default:
        return gray;
    }
  }

  static Color getChallengeStatusBackgroundColor(int status) {
    switch (status) {
      case 0:
        return gray.withValues(alpha: 0.5);
      case 1:
        return green.withValues(alpha: 0.2);
      case 2:
        return colorAccent.withValues(alpha: 0.2);
      case 3:
        return colorPrimary.withValues(alpha: 0.2);
      default:
        return gray.withValues(alpha: 0.5);
    }
  }

  static String getRankLabel(int rank) {
    switch (rank) {
      case 1:
        return "1st";
      case 2:
        return "2nd";
      case 3:
        return "3rd";
      default:
        return "${rank}th";
    }
  }
  /* Report reson dialog open */

  static Future addReportDialog({
    required BuildContext context,
    String? reportUserId,
    reelId,
    contentType,
  }) {
    return showDialog(
      context: context,
      builder: (context) {
        return ReportReasonWidget(
          reelId: reelId,
          reportUserId: reportUserId,
          contentType: contentType,
        );
      },
    );
  }

  static Future<void> lanchAdsUrl(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.platformDefault,
        webViewConfiguration: const WebViewConfiguration(
          enableJavaScript: true,
        ),
      );
    } else {
      throw "Could not launch $url";
    }
  }

  static Widget buildBackBtn(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      focusColor: Colors.grey.withValues(alpha: 127),
      onTap: () {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      },
      child: Icon(Icons.arrow_back, size: 25, color: white),
    );
  }

  static Future<void> saveUserCreds({
    required dynamic userID,
    required firebaseId,
    required channelName,
    required fullName,
    required email,
    required mobileNumber,
    required countrycode,
    required countryname,
    required image,
    required deviceType,
    required deviceToken,
    required userIsBuy,
    required walletBalance,
    required walletEarning,
    required type,
    isVerified,
    isPrivate,
    isBlock,
    isLive,
    String? isSubscription,
    String? userFollowers,
    String? isEligible,
    String? isSubscribed,
  }) async {
    SharedPre sharedPref = SharedPre();
    if (userID != null) {
      await sharedPref.save("userid", userID);
      await sharedPref.save("firebaseid", firebaseId);
      await sharedPref.save("channelname", channelName);
      await sharedPref.save("fullname", fullName);
      await sharedPref.save("email", email);
      await sharedPref.save("mobilenumber", mobileNumber);
      await sharedPref.save("countrycode", countrycode);
      await sharedPref.save("countryname", countryname);
      await sharedPref.save("image", image);
      await sharedPref.save("devicetype", deviceType);
      await sharedPref.save("devicetoken", deviceToken);
      await sharedPref.save("userIsBuy", userIsBuy);
      await sharedPref.save("walletBalance", walletBalance);
      await sharedPref.save("walletEarning", walletEarning);
      await sharedPref.save("isVerified", isVerified);
      await sharedPref.save("isPrivate", isPrivate);
      await sharedPref.save("isBlock", isBlock ?? "0");
      await sharedPref.save("isLive", isLive ?? "0");
      await sharedPref.save("type", type ?? "");

      await sharedPref.save("isSubscription", isSubscription ?? "0");
      await sharedPref.save("userFollowers", userFollowers ?? "0");
      await sharedPref.save("isEligible", isEligible ?? "0");
      await sharedPref.save("isSubscribed", isSubscribed ?? "");
    } else {
      await sharedPref.remove("userid");
      await sharedPref.remove("firebaseid");
      await sharedPref.remove("channelname");
      await sharedPref.remove("fullname");
      await sharedPref.remove("email");
      await sharedPref.remove("mobilenumber");
      await sharedPref.remove("countrycode");
      await sharedPref.remove("countryname");
      await sharedPref.remove("image");
      await sharedPref.remove("devicetype");
      await sharedPref.remove("devicetoken");
      await sharedPref.remove("userIsBuy");
      await sharedPref.remove("walletBalance");
      await sharedPref.remove("walletEarning");
      await sharedPref.remove("isVerified");
      await sharedPref.remove("isPrivate");
      await sharedPref.remove("isBlock");
      await sharedPref.remove("isLive");
      await sharedPref.remove("type");

      await sharedPref.remove("isSubscription");
      await sharedPref.remove("userFollowers");
      await sharedPref.remove("isEligible");
      await sharedPref.remove("isSubscribed");
    }

    Constant.userID = await sharedPref.read("userid");
    Constant.fullName = await sharedPref.read("fullname");
    Constant.channelName = await sharedPref.read("channelname");
    Constant.firebaseId = await sharedPref.read('firebaseid');
    Constant.email = await sharedPref.read('email');
    Constant.userImage = await sharedPref.read('image');
    Constant.isBuy = await sharedPref.read('userIsBuy');
    Constant.isVerified = await sharedPref.read('isVerified');
    Constant.isPrivate = await sharedPref.read('isPrivate');

    Constant.isSubscription = await sharedPref.read('isSubscription');
    Constant.userFollowers = await sharedPref.read('userFollowers');
    Constant.isEligible = await sharedPref.read('isEligible');
    Constant.isSubscribed = await sharedPref.read('isSubscribed');
  }

  static Future<void> setUserId() async {
    SharedPre sharedPref = SharedPre();
    await sharedPref.remove("userid");
    await sharedPref.remove("firebaseid");
    await sharedPref.remove("channelname");
    await sharedPref.remove("fullname");
    await sharedPref.remove("email");
    await sharedPref.remove("mobilenumber");
    await sharedPref.remove("countrycode");
    await sharedPref.remove("countryname");
    await sharedPref.remove("image");
    await sharedPref.remove("devicetype");
    await sharedPref.remove("devicetoken");
    await sharedPref.remove("userIsBuy");
    await sharedPref.remove("walletBalance");
    await sharedPref.remove("walletEarning");
    await sharedPref.remove("isVerified");
    await sharedPref.remove("isPrivate");
    await sharedPref.remove("isBlock");
    await sharedPref.remove("isLive");
    await sharedPref.remove("type");

    await sharedPref.remove("isSubscription");
    await sharedPref.remove("userFollowers");
    await sharedPref.remove("isEligible");
    await sharedPref.remove("isSubscribed");
  }

  static Future<void> saveLiveStreamARKey() async {
    SharedPre sharedPref = SharedPre();
    /* Live Streaming Field */
    String? liveAppID, liveAppSign, liveServerSecret;
    liveAppID = await sharedPref.read("live_appid");
    printLog("liveAppID :=========> $liveAppID");
    liveAppSign = await sharedPref.read("live_appsign");
    liveServerSecret = await sharedPref.read("live_serversecret");
    await sharedPref.read("is_live_streaming_fake");
    /* Deep AR Field */
    String? androidLicenseKey, iosLicenseKey;

    /* Changes  */
    androidLicenseKey = await sharedPref.read("deepar_android_key");
    iosLicenseKey = await sharedPref.read("deepar_ios_key");

    /* ============================ LiveStream Start ============================ */
    // if (isFake != null) {
    //   Constant.isFake = isFake;
    //   printLog("isFake :=========> ${Constant.isFake}");
    // }
    if (liveAppID != null) {
      Constant.liveAppId = liveAppID;
      printLog("liveAppId :=========> ${Constant.liveAppId}");
    }
    if (liveAppSign != null) {
      Constant.liveAppSign = liveAppSign;
      printLog("liveAppSign :=======> ${Constant.liveAppSign}");
    }
    if (liveServerSecret != null) {
      Constant.liveServerSecret = liveServerSecret;
      printLog("liveServerSecret :==> ${Constant.liveServerSecret}");
    }
    /* ============================ LiveStream End ============================ */

    /* ============================ DeepAr Start ============================ */
    if (androidLicenseKey != null) {
      Constant.effectAndroidLicenseKey = androidLicenseKey;
      printLog(
        "effectAndroidLicenseKey :=======> ${Constant.effectAndroidLicenseKey}",
      );
    }

    if (iosLicenseKey != null) {
      Constant.effectIosLicenseKey = iosLicenseKey;
      printLog("effectIosLicenseKey :=======> ${Constant.effectIosLicenseKey}");
    }
    /* ============================ DeepAr End ============================ */
  }

  /* Custom Appbar With SidePanel Start */

  static int crossAxisCount(BuildContext context) {
    if (MediaQuery.of(context).size.width > 1600) {
      return 10;
    } else if (MediaQuery.of(context).size.width > 1200) {
      return 8;
    } else if (MediaQuery.of(context).size.width > 800) {
      return 6;
    } else if (MediaQuery.of(context).size.width > 400) {
      return 4;
    } else {
      return 3;
    }
  }

  /* Gradient Border Widget */
  static Widget gradientBorder({
    required Widget child,
    required double width,
    required double height,
    double? thickness,
    required double radius,
  }) {
    return SizedBox(
      width: width,
      height: height,
      child: GradientGlowBorder.solid(
        borderRadius: BorderRadius.all(Radius.circular(radius)),
        blurRadius: 1,
        colors: [gradient1, gradient2, gradient3, gradient4, gradient5],
        animate: true,
        animationCurve: Curves.linear,
        animationDuration: Duration(seconds: 2),
        glowOpacity: 1,
        spreadRadius: 0,
        thickness: thickness ?? 3.0,
        child: child,
      ),
    );
  }

  /* Url Open in Web */
  static Future<void> redirectToUrl(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(
      uri,
      mode: LaunchMode.platformDefault,
      webViewConfiguration: const WebViewConfiguration(enableJavaScript: true),
    )) {
      throw 'Could not launch $url';
    }
  }

  /* Phone call */
  static Future<void> makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      throw 'Could not launch $phoneUri';
    }
  }

  /* Google AdMob Methods End */

  static Future<bool> checkPremiumUser() async {
    SharedPre sharedPre = SharedPre();
    String? isPremiumBuy = await sharedPre.read("userIsBuy");
    Constant.isBuy = await sharedPre.read("userIsBuy");
    printLog('checkPremiumUser isPremiumBuy ==> $isPremiumBuy');
    if (isPremiumBuy != null && isPremiumBuy == "1") {
      return true;
    } else {
      return false;
    }
  }

  static void updatePremium(String isPremiumBuy) async {
    printLog('updatePremium isPremiumBuy ==> $isPremiumBuy');
    SharedPre sharedPre = SharedPre();
    await sharedPre.save("userIsBuy", isPremiumBuy);
    String? isPremium = await sharedPre.read("userIsBuy");
    Constant.isBuy = await sharedPre.read("userIsBuy");
    printLog('updatePremium ===============> $isPremium');
  }

  /* Google AdMob Methods End */
  static Widget showBannerAd(BuildContext context) {
    if (!kIsWeb) {
      return Container(
        constraints: BoxConstraints(
          minHeight: 0,
          minWidth: 0,
          maxWidth: MediaQuery.sizeOf(context).width,
        ),
        child: AdHelper.bannerAd(context),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  static Widget showPreloadedNativeAd(NativeAd? ad) {
    if (kIsWeb || (AdHelper.isPremiumBuy ?? false) || ad == null) {
      return const SizedBox.shrink();
    }
    return SizedBox(height: 370, child: AdWidget(ad: ad));
  }

  static Widget showNativeAd(BuildContext context) {
    if (kIsWeb || (AdHelper.isPremiumBuy ?? false)) {
      return const SizedBox.shrink();
    }
    return AdHelper.nativeAdWidget();
  }

  static dynamic loadAds(BuildContext context) async {
    bool? isPremiumBuy = await Utils.checkPremiumUser();
    printLog("loadAds isPremiumBuy :==> $isPremiumBuy");
    if (context.mounted) {
      AdHelper.getAds(context);
    }
    if (!kIsWeb && !isPremiumBuy) {
      AdHelper.createInterstitialAd();
      AdHelper.createRewardedAd();
    }
  }

  static Future<String> prepareSaveDir() async {
    String localPath = (await _getSavedDir())!;
    final savedDir = Directory(localPath);

    if (!(await savedDir.exists())) {
      await savedDir.create(recursive: true);
    }
    return localPath;
  }

  static Future<String?> _getSavedDir() async {
    String? externalStorageDirPath;

    if (Platform.isAndroid) {
      final directory = await getExternalStorageDirectory();
      try {
        externalStorageDirPath = "${directory?.absolute.path}/downloads/";
      } catch (err, st) {
        printLog('failed to get downloads path: $err, $st');
        externalStorageDirPath = "${directory?.absolute.path}/downloads/";
      }
    } else if (Platform.isIOS) {
      externalStorageDirPath =
          (await getApplicationDocumentsDirectory()).absolute.path;
    }

    return externalStorageDirPath;
  }

  static Widget buildFeedShimmer(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),

      decoration: BoxDecoration(
        border: Border.all(
          width: 1,
          color: kIsWeb ? colorPrimaryDark : transparent,
        ),
      ),
      child: Column(
        mainAxisAlignment: .start,
        crossAxisAlignment: .start,
        children: [
          // Profile row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: Row(
              children: [
                kIsWeb
                    ? CustomWidget.circular(width: 35, height: 35)
                    : Utils.gradientBorder(
                        width: 40,
                        height: 40,
                        radius: 200,
                        child: const CustomWidget.circular(
                          width: 35,
                          height: 35,
                        ),
                      ),

                const Expanded(
                  child: Column(
                    mainAxisAlignment: .start,
                    crossAxisAlignment: .start,
                    children: [
                      CustomWidget.roundrectborder(height: 10, width: 150),
                      CustomWidget.roundrectborder(height: 10, width: 100),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                CustomWidget.roundrectborder(height: 30, width: 100),
                const SizedBox(width: 10),
                const CustomWidget.circular(height: 30, width: 30),
              ],
            ),
          ),
          SizedBox(height: 10),
          CustomWidget.rectangular(
            width: MediaQuery.sizeOf(context).width,
            height: 350,
          ),
          // Like, comment, share, gift row (static icons and counts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Column(
              crossAxisAlignment: .start,
              mainAxisAlignment: .start,
              children: [
                Row(
                  mainAxisAlignment: .spaceBetween,
                  crossAxisAlignment: .center,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: .start,
                        crossAxisAlignment: .center,
                        children: [
                          Iconify(
                            Carbon.favorite_filled,
                            color: gray,
                            size: 22,
                          ),
                          SizedBox(width: 4),
                          CustomWidget.roundcorner(
                            height: 10,
                            width: 24,
                          ), // static like count
                          SizedBox(width: 14),
                          Iconify(Uil.comment_dots, color: gray, size: 22),
                          SizedBox(width: 4),
                          CustomWidget.roundcorner(
                            height: 10,
                            width: 24,
                          ), // static comment count
                          SizedBox(width: 14),
                          Iconify(Carbon.send_alt, color: gray, size: 22),
                          SizedBox(width: 4),
                          CustomWidget.roundcorner(
                            height: 10,
                            width: 24,
                          ), // static share count
                          SizedBox(width: 14),
                          Iconify(Ri.gift_fill, color: gray, size: 22),
                          SizedBox(width: 4),
                          CustomWidget.roundcorner(
                            height: 10,
                            width: 24,
                          ), // static gift count
                        ],
                      ),
                    ),
                    CustomWidget.roundcorner(
                      height: 22,
                      width: 22,
                    ), // bookmark shimmer
                  ],
                ),
                // Title and content shimmer
                CustomWidget.roundcorner(
                  height: 10,
                  width: MediaQuery.sizeOf(context).width,
                ),
                CustomWidget.roundcorner(
                  height: 10,
                  width: MediaQuery.sizeOf(context).width,
                ),
                CustomWidget.roundcorner(
                  height: 10,
                  width: MediaQuery.sizeOf(context).width,
                ),
                CustomWidget.roundcorner(
                  height: 10,
                  width: MediaQuery.sizeOf(context).width * 0.6,
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  children: List.generate(4, (index) {
                    return const CustomWidget.roundcorner(
                      width: 90,
                      height: 10,
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget adsWidgetShimmer(BuildContext context) {
    return Column(
      children: [
        /* Profile data */
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            crossAxisAlignment: .center,
            mainAxisAlignment: .start,
            spacing: 12,
            children: [
              kIsWeb
                  ? CustomWidget.circular(width: 35, height: 35)
                  : Utils.gradientBorder(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: CustomWidget.circular(width: 35, height: 35),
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
                    Row(
                      children: [
                        Flexible(
                          fit: FlexFit.loose,
                          child: CustomWidget.roundcorner(
                            width: 200,
                            height: 10,
                          ),
                        ),
                        SizedBox(width: 10),

                        Icon(Icons.verified, color: blue, size: 16),
                      ],
                    ),
                    CustomWidget.roundcorner(width: 150, height: 10),
                  ],
                ),
              ),

              CustomWidget.roundcorner(width: 200, height: 30),
            ],
          ),
        ),
        /* Upload image show */
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.35,
          width: MediaQuery.sizeOf(context).width,
          child: Stack(
            children: [
              CustomWidget.rectangular(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.sizeOf(context).height,
              ),

              /* Custome Button */
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: AnimatedContainer(
                  padding: EdgeInsets.fromLTRB(10, 12, 10, 12),
                  duration: Duration(milliseconds: 600),
                  decoration: BoxDecoration(color: colorAccent),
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
                      Icon(Icons.arrow_forward_ios, color: white, size: 16),
                      SizedBox(width: 10),
                      Icon(Icons.fullscreen, color: white, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        /* END */
        SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Column(
            crossAxisAlignment: .start,
            mainAxisAlignment: .start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Iconify(Carbon.favorite_filled, color: gray, size: 22),
                        SizedBox(width: 4),
                        CustomWidget.roundcorner(
                          height: 10,
                          width: 24,
                        ), // static like count
                        SizedBox(width: 14),
                        Iconify(Uil.comment_dots, color: gray, size: 22),
                        SizedBox(width: 4),
                        CustomWidget.roundcorner(
                          height: 10,
                          width: 24,
                        ), // static comment count
                        SizedBox(width: 14),
                        Iconify(Carbon.send_alt, color: gray, size: 22),
                        SizedBox(width: 4),
                        CustomWidget.roundcorner(
                          height: 10,
                          width: 24,
                        ), // static share count
                        SizedBox(width: 14),
                        Iconify(Ri.gift_fill, color: gray, size: 22),
                        SizedBox(width: 4),
                        CustomWidget.roundcorner(
                          height: 10,
                          width: 24,
                        ), // static gift count
                      ],
                    ),
                  ),
                  CustomWidget.roundcorner(
                    height: 22,
                    width: 22,
                  ), // bookmark shimmer
                ],
              ),
              // Title and content shimmer
              CustomWidget.roundcorner(
                height: 10,
                width: MediaQuery.sizeOf(context).width,
              ),
              CustomWidget.roundcorner(
                height: 10,
                width: MediaQuery.sizeOf(context).width,
              ),
              CustomWidget.roundcorner(
                height: 10,
                width: MediaQuery.sizeOf(context).width,
              ),
              CustomWidget.roundcorner(
                height: 10,
                width: MediaQuery.sizeOf(context).width * 0.6,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
