import 'dart:io';
import '../localization/localization_settings_page.dart';
import 'video_data_settings.dart';

import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '/pages/mydownloads.dart';
import '/livestream/liveuserlist.dart';
import '/pages/account_privacy.dart';
import '/pages/blockuserlist.dart';
import '/pages/change_password.dart';
import '/pages/chooselanguage.dart';
import '/pages/commonpage.dart';
import '/pages/login.dart';
import '/pages/myqrcode.dart';
import '/pages/notificationpage.dart';
import '/pages/savepost.dart';
import '/pages/transactionlist.dart';
import '/pages/userreportlist.dart';
import '/pages/wallet.dart';
import '/provider/generalprovider.dart';
import '/provider/profileprovider.dart';
import '/provider/settingprovider.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/sharedpre.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/utils/color.dart';
import '/widget/mytext.dart';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingState();
}

class _SettingState extends State<Setting> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  double? width, height;
  SettingProvider settingProvider = SettingProvider();
  String? userName, userType, userMobileNo, type;
  final playlistTitleController = TextEditingController();
  bool isPublic = false;
  bool isPrivate = false;
  String playlistType = "0";
  SharedPre sharedPref = SharedPre();
  final passwordController = TextEditingController();
  late ProfileProvider profileProvider;

  @override
  void initState() {
    super.initState();
    profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    settingProvider = Provider.of<SettingProvider>(context, listen: false);
    getType();
    getApi();
  }

  Future<void> getType() async {
    type = await SharedPre().read("type");
    if (mounted) {
      setState(() {});
    }
  }

  void getApi() => Future.wait([
    settingProvider.getPages(),
    settingProvider.getSocialLink(),
  ]);

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(context, "settings", true),
      body: Consumer<SettingProvider>(
        builder: (context, settingProvider, child) {
          return Column(
            children: [
              Expanded(
                child: SafeArea(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        /* Change Password */
                        type == "4"
                            ? settingItem(
                                "",
                                Icons.lock,
                                "change_password",
                                false,
                                () {
                                  Utils.navigatePage(
                                    context,
                                    ChangePassword(),
                                    "2",
                                  );
                                },
                              )
                            : const SizedBox.shrink(),
                        settingItem(
                          "",
                          Icons.video_settings_outlined,
                          "Performance & Data Usage",
                          false,
                          () {
                            Utils.navigatePage(
                              context,
                              const VideoDataSettingsPage(),
                              "2",
                            );
                          },
                        ),

                        settingItem(
                          "",
                          Icons.notifications,
                          "notification",
                          false,
                          () {
                            Utils.navigatePage(
                              context,
                              NotificationPage(),
                              "2",
                            );
                          },
                        ),

                        /* Save Post Page */
                        settingItem(
                          "",
                          Icons.bookmark_outline,
                          "save_post",
                          false,
                          () {
                            Utils.navigatePage(context, const SavePost(), "2");
                          },
                        ),
                        /* Live user list */
                        settingItem(
                          "",
                          Icons.person,
                          "live_user_list",
                          false,
                          () {
                            Utils.navigatePage(
                              context,
                              const LiveUserList(),
                              "2",
                            );
                          },
                        ),

                        /* My QR Code */
                        settingItem(
                          "",
                          Icons.qr_code_rounded,
                          "my_qr_code",
                          false,
                          () {
                            if (Utils.checkLoginUser(context)) {
                              Utils.navigatePage(
                                context,
                                MyQrCode(
                                  userId: Constant.userID,
                                  userName: Constant.channelName,
                                ),
                                "2",
                              );
                            }
                          },
                        ),
                        Utils.buildGradLine(),
                        /* Download Privacy */
                        settingItem(
                          "",
                          Icons.download,
                          "download_reel",
                          false,
                          () {
                            if (Utils.checkLoginUser(context)) {
                              Utils.navigatePage(
                                context,
                                const MyDownloads(),
                                "2",
                              );
                            }
                          },
                        ),
                        Utils.buildGradLine(),
                        /* Account Privacy */
                        settingItem(
                          "",
                          Icons.lock_outline_rounded,
                          "account_privacy",
                          false,
                          () {
                            if (Utils.checkLoginUser(context)) {
                              Utils.navigatePage(
                                context,
                                const AccountPrivacy(),
                                "2",
                              );
                            }
                          },
                        ),
                        Utils.buildGradLine(),
                        settingItem(
                          "",
                          Icons.public_rounded,
                          "Timezone",
                          false,
                          () {
                            if (Utils.checkLoginUser(context)) {
                              Utils.navigatePage(
                                context,
                                const LocalizationSettingsPage(),
                                "2",
                              );
                            }
                          },
                        ),
                        Utils.buildGradLine(),
                        /* Block User Data */
                        settingItem("", Icons.block, "blockuser", false, () {
                          if (Utils.checkLoginUser(context)) {
                            Utils.navigatePage(
                              context,
                              const BlockUserList(),
                              "2",
                            );
                          }
                        }),
                        /* User Add Report the Reel and Feed */
                        settingItem(
                          "",
                          Icons.report,
                          "user_report_list",
                          false,
                          () {
                            Utils.navigatePage(
                              context,
                              const UserReportList(),
                              "2",
                            );
                          },
                        ),

                        // /* Who Can See Post */
                        // settingItemDropdown(
                        //   Icons.visibility_outlined,
                        //   "who_can_see_post",
                        //   _whoCanSeePost,
                        //   (val) {
                        //     if (val != null) {
                        //       setState(() => _whoCanSeePost = val);
                        //     }
                        //   },
                        // ),
                        // /* Show My Following */
                        // settingItemSwitch(
                        //   "",
                        //   Icons.people_outline,
                        //   "show_my_following",
                        //   false,
                        //   _showMyFollowing,
                        //   (val) => setState(() => _showMyFollowing = val),
                        // ),
                        // /* Show Chat Button */
                        // settingItemSwitch(
                        //   "",
                        //   Icons.chat_bubble_outline,
                        //   "show_chat_button",
                        //   false,
                        //   _showChatButton,
                        //   (val) => setState(() => _showChatButton = val),
                        // ),
                        Utils.buildGradLine(),

                        /* Notification Page */
                        settingItem(
                          "",
                          Icons.history,
                          "my_transactions",
                          false,
                          () {
                            Utils.navigatePage(
                              context,
                              const TranscationList(type: "package_type"),
                              "2",
                            );
                          },
                        ),

                        /* Coin Wallet  Data */
                        settingItem("", Icons.wallet, "coin_wallet", false, () {
                          Utils.navigatePage(context, const Wallet(), "2");
                        }),
                        /* Coin Wallet Transaction Data */
                        settingItem(
                          "",
                          Icons.wallet,
                          "cointransectionhistory",
                          false,
                          () {
                            Utils.navigatePage(
                              context,
                              const TranscationList(type: "coin_type"),
                              "2",
                            );
                          },
                        ),
                        Utils.buildGradLine(),
                        /* chooselanguage  */
                        settingItem(
                          "",
                          Icons.translate,
                          "chooselanguage",
                          false,
                          () {
                            Utils.navigatePage(
                              context,
                              const ChooseLanguage(),
                              "2",
                            );
                          },
                        ),

                        /* Get Pages Api*/
                        buildPages(),
                        /* Delete Account */
                        Constant.userID == null
                            ? const SizedBox.shrink()
                            : settingItem(
                                "",
                                Icons.delete,
                                Constant.userID != null
                                    ? "deleteaccount"
                                    : "deleteaccount",
                                false,
                                () {
                                  deleteConfirmDialog(
                                    title: "deleteaccount",
                                    subTile:
                                        "are_you_sure_want_to_delete_account",
                                    btnTitle: "deleteaccount",
                                  );
                                },
                              ),

                        /* Login Logout */
                        SizedBox(height: 30),
                        InkWell(
                          onTap: () {
                            Constant.userID != null
                                ? deleteConfirmDialog(
                                    title: "confirmsognout",
                                    subTile: "areyousurewanrtosignout",
                                    btnTitle: "logout",
                                  )
                                : Utils.navigatePage(
                                    context,
                                    const Login(),
                                    "2",
                                  );
                          },
                          child: Container(
                            width: MediaQuery.sizeOf(context).width,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: black,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: MyText(
                              color: colorPrimary,
                              text: Constant.userID != null
                                  ? "logout"
                                  : "login",
                              textalign: TextAlign.left,
                              fontsizeNormal: Dimens.textBig,
                              multilanguage: true,
                              maxline: 2,
                              fontwaight: FontWeight.w600,
                              overflow: TextOverflow.ellipsis,
                              fontstyle: FontStyle.normal,
                            ),
                          ),
                        ),
                        // subsciptionDisc(),
                        SizedBox(height: 20),
                        socialLinkList(),
                        SizedBox(height: 20),
                        /* company name and logo */
                        MyText(
                          color: white,
                          text: Constant.companyName ?? "Divinetechs",
                          fontsizeNormal: Dimens.textlargeBig,
                          maxline: 1,
                          fontwaight: FontWeight.w400,
                          overflow: TextOverflow.ellipsis,
                          textalign: TextAlign.center,
                          fontstyle: FontStyle.italic,
                          multilanguage: false,
                        ),
                        SizedBox(height: 8),
                        MyNetworkImage(
                          height: 120,
                          width: 150,
                          fit: BoxFit.fill,
                          imagePath: Constant.companyLogo ?? '',
                        ),
                        SizedBox(height: 20),
                        MyText(
                          color: white,
                          text: "App Version ${Constant.appVersion ?? ""}",
                          fontsizeNormal: Dimens.textTitle,
                          maxline: 1,
                          fontwaight: FontWeight.w600,
                          overflow: TextOverflow.ellipsis,
                          textalign: TextAlign.center,
                          fontstyle: FontStyle.normal,
                          multilanguage: false,
                        ),
                        SizedBox(height: 20),
                        MyText(
                          color: white,
                          text:
                              "© 2026 ${Constant.appName}. All rights reserved.",
                          fontsizeNormal: Dimens.textMedium,
                          maxline: 1,
                          fontwaight: FontWeight.w500,
                          textalign: TextAlign.center,
                          fontstyle: FontStyle.normal,
                          multilanguage: false,
                        ),
                      ],
                    ),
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

  Widget buildPages() {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      removeBottom: true,
      child: ListView.builder(
        itemCount: settingProvider.getpagesModel.result?.length ?? 0,
        scrollDirection: Axis.vertical,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemBuilder: (BuildContext context, int index) {
          return settingItem(
            settingProvider.getpagesModel.result?[index].icon.toString() ?? "",
            null,
            settingProvider.getpagesModel.result?[index].title.toString() ?? "",
            true,
            () {
              Utils.navigatePage(
                context,
                Commonpage(
                  title:
                      settingProvider.getpagesModel.result?[index].title
                          .toString() ??
                      "",
                  url:
                      settingProvider.getpagesModel.result?[index].url
                          .toString() ??
                      "",
                  multilanguage: false,
                ),
                "2",
              );
            },
          );
        },
      ),
    );
  }

  Widget settingItem(
    String imagepath,
    iconData,
    String title,
    bool isPages,
    onTap, {
    isIconiy,
    iconifyName,
  }) {
    return InkWell(
      hoverColor: transparent,
      highlightColor: transparent,
      autofocus: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 600),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            isPages == true
                ? MyNetworkImage(
                    width: 22,
                    height: 22,
                    imagePath: imagepath,
                    isPagesIcon: false,
                    color: white,
                    fit: BoxFit.contain,
                  )
                : isIconiy == true
                ? Iconify(iconifyName, size: 20, color: white)
                : Icon(iconData, size: 20, color: white),
            const SizedBox(width: 15),
            Expanded(
              child: MyText(
                color: white,
                text: title,
                textalign: TextAlign.left,
                fontsizeNormal: Dimens.textTitle,
                multilanguage: isPages == true ? false : true,
                maxline: 2,
                fontwaight: FontWeight.w500,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: white),
          ],
        ),
      ),
    );
  }

  Widget settingItemSwitch(
    String imagepath,
    iconData,
    String title,
    bool isPages,
    bool switchValue,
    Function(bool) onSwitchChanged,
  ) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 600),
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
      child: Row(
        children: [
          isPages == true
              ? MyNetworkImage(
                  width: 22,
                  height: 22,
                  imagePath: imagepath,
                  isPagesIcon: false,
                  color: white,
                  fit: BoxFit.contain,
                )
              : Icon(iconData, size: 20, color: white),
          const SizedBox(width: 15),
          Expanded(
            child: MyText(
              color: white,
              text: title,
              textalign: TextAlign.left,
              fontsizeNormal: Dimens.textTitle,
              multilanguage: isPages == true ? false : true,
              maxline: 2,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ),
          Switch(
            value: switchValue,
            onChanged: onSwitchChanged,
            activeThumbColor: colorPrimary,
            inactiveTrackColor: gray,
            inactiveThumbColor: white,
          ),
        ],
      ),
    );
  }

  Widget settingItemDropdown(
    IconData iconData,
    String title,
    String selectedValue,
    Function(String?) onChanged,
  ) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 600),
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
      child: Row(
        children: [
          Icon(iconData, size: 20, color: white),
          const SizedBox(width: 15),
          Expanded(
            child: MyText(
              color: white,
              text: title,
              textalign: TextAlign.left,
              fontsizeNormal: Dimens.textTitle,
              multilanguage: true,
              maxline: 2,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: secondGray,
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedValue,
                isDense: true,
                dropdownColor: colorPrimaryDark,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: white,
                  size: 20,
                ),
                items: [
                  DropdownMenuItem(
                    value: "everyone",
                    child: MyText(
                      color: white,
                      text: "everyone",
                      multilanguage: true,
                      fontsizeNormal: Dimens.textTitle,
                      maxline: 1,
                      fontwaight: FontWeight.w500,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                      textalign: TextAlign.left,
                    ),
                  ),
                  DropdownMenuItem(
                    value: "only_followers",
                    child: MyText(
                      color: white,
                      text: "only_followers",
                      multilanguage: true,
                      fontsizeNormal: Dimens.textTitle,
                      maxline: 1,
                      fontwaight: FontWeight.w500,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                      textalign: TextAlign.left,
                    ),
                  ),
                ],
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void deleteConfirmDialog({dynamic title, subTile, btnTitle}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: colorPrimaryDark,
      isScrollControlled: true,
      showDragHandle: true,
      isDismissible: true,
      enableDrag: true,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      builder: (BuildContext context) {
        return Consumer<SettingProvider>(
          builder: (context, settingProvider, child) {
            return Wrap(
              children: <Widget>[
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(23, 6, 23, 6),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        MyText(
                          color: white,
                          text: title,
                          multilanguage: true,
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textTitle,
                          fontwaight: FontWeight.bold,
                          maxline: 1,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                        const SizedBox(height: 3),
                        MyText(
                          color: white,
                          text: subTile,
                          multilanguage: true,
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textSmall,
                          fontwaight: FontWeight.w500,
                          maxline: 1,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: .end,
                          crossAxisAlignment: .end,
                          children: [
                            _buildDialogBtn(
                              title: 'cancel',
                              isPositive: false,
                              isMultilang: true,
                              onClick: () {
                                Navigator.pop(context);
                              },
                            ),
                            const SizedBox(width: 20),
                            _buildDialogBtn(
                              title: btnTitle,
                              isPositive: true,
                              isMultilang: true,
                              onClick: () async {
                                final generalProvider =
                                    Provider.of<GeneralProvider>(
                                      context,
                                      listen: false,
                                    );
                                if (title == "delete_accounts") {
                                  await settingProvider.getDeleteAccount();
                                  if (!context.mounted) return;
                                  if (settingProvider.successModel.status ==
                                      200) {
                                    Utils.displaySuccessMotionToast(
                                      context,
                                      "success",
                                      settingProvider.successModel.message ??
                                          "",
                                      false,
                                    );
                                  } else {
                                    Utils.displaySuccessMotionToast(
                                      context,
                                      "fail",
                                      settingProvider.successModel.message ??
                                          "",
                                      false,
                                    );
                                  }
                                }
                                // Firebase Signoutresponsive_framework

                                await _auth.signOut();
                                if (Platform.isAndroid) {
                                  await GoogleSignIn.instance.disconnect();
                                } else {
                                  await GoogleSignIn.instance.signOut();
                                }
                                Constant.userID = null;
                                Constant.firebaseId = null;
                                Constant.isBuy = null;
                                Constant.userImage = null;
                                Constant.isVerified = null;
                                Constant.channelName = null;
                                Constant.isPrivate = null;
                                Constant.email = null;

                                await settingProvider.getLogout();
                                await Utils.setUserId();
                                try {
                                  await OneSignal.User.pushSubscription
                                      .optOut();
                                } catch (e) {
                                  debugPrint("Delete token error: $e");
                                }

                                settingProvider.providerNoti();
                                generalProvider.providerNoti();

                                if (!context.mounted) return;
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(builder: (_) => Login()),
                                  (route) => route.isFirst,
                                );
                                generalProvider.clearProvider();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      if (!mounted) return;

      setState(() {});
    });
  }

  Widget _buildDialogBtn({
    required String title,
    required bool isPositive,
    required bool isMultilang,
    required Function() onClick,
  }) {
    return InkWell(
      onTap: onClick,
      child: Container(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isPositive ? colorPrimary : transparent,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(width: 0.5, color: white),
        ),
        child: MyText(
          color: isPositive ? white : white,
          text: title,
          multilanguage: isMultilang,
          textalign: TextAlign.center,
          fontsizeNormal: Dimens.textTitle,
          maxline: 1,
          overflow: TextOverflow.ellipsis,
          fontwaight: FontWeight.w500,
          fontstyle: FontStyle.normal,
        ),
      ),
    );
  }

  Widget subsciptionDisc() {
    if (Constant.userID != null) {
      return Consumer<ProfileProvider>(
        builder: (context, profileprovider, child) {
          if (profileprovider.loading) {
            return const SizedBox.shrink();
          } else {
            if (profileprovider.profileModel.result?[0].isBuy == 1) {
              return Container(
                width: MediaQuery.of(context).size.width,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                color: colorPrimaryDark,
                margin: const EdgeInsets.fromLTRB(0, 15, 0, 0),
                child: Row(
                  mainAxisAlignment: .spaceBetween,
                  crossAxisAlignment: .center,
                  children: [
                    Column(
                      mainAxisAlignment: .center,
                      crossAxisAlignment: .start,
                      children: [
                        MyText(
                          color: white,
                          text: "active",
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textMedium,
                          multilanguage: true,
                          maxline: 2,
                          fontwaight: FontWeight.w500,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: .start,
                          children: [
                            MyText(
                              color: colorPrimary,
                              text:
                                  profileprovider
                                      .profileModel
                                      .result?[0]
                                      .packageName
                                      .toString() ??
                                  "",
                              textalign: TextAlign.left,
                              fontsizeNormal: Dimens.textBig,
                              multilanguage: false,
                              maxline: 2,
                              fontwaight: FontWeight.w800,
                              overflow: TextOverflow.ellipsis,
                              fontstyle: FontStyle.normal,
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.fromLTRB(10, 3, 10, 3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50),
                                color: white,
                              ),
                              child: MyText(
                                color: black,
                                text:
                                    "${Constant.currencySymbol} ${profileprovider.profileModel.result?[0].packagePrice.toString() ?? ""}",
                                textalign: TextAlign.left,
                                fontsizeNormal: Dimens.textMedium,
                                multilanguage: false,
                                maxline: 2,
                                fontwaight: FontWeight.w500,
                                overflow: TextOverflow.ellipsis,
                                fontstyle: FontStyle.normal,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            } else {
              return const SizedBox.shrink();
            }
          }
        },
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Widget socialLinkList() {
    if (settingProvider.loading) {
      return const SizedBox.shrink();
    } else {
      if (settingProvider.socialLinkModel.status == 200 &&
          settingProvider.socialLinkModel.result != null) {
        return Row(
          spacing: 10,
          crossAxisAlignment: .center,
          mainAxisAlignment: .center,
          children: List.generate(
            settingProvider.socialLinkModel.result?.length ?? 0,
            (position) {
              return InkWell(
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                onTap: () {
                  Utils.navigatePage(
                    context,
                    Commonpage(
                      title:
                          settingProvider.socialLinkModel.result?[position].name
                              .toString() ??
                          "",
                      url:
                          settingProvider.socialLinkModel.result?[position].url
                              .toString() ??
                          "",
                      multilanguage: false,
                    ),
                    "2",
                  );
                },
                child: MyNetworkImage(
                  height: 45,
                  width: 45,
                  fit: BoxFit.cover,
                  imagePath:
                      settingProvider.socialLinkModel.result?[position].image
                          .toString() ??
                      "",
                ),
              );
            },
          ),
        );
      } else {
        return const SizedBox.shrink();
      }
    }
  }
}

// LocalizationSettingsPage available for navigation.
