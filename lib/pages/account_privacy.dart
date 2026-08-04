import 'dart:io';

import '/provider/account_privacy_provider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';

class AccountPrivacy extends StatefulWidget {
  const AccountPrivacy({super.key});

  @override
  State<AccountPrivacy> createState() => _AccountPrivacyState();
}

class _AccountPrivacyState extends State<AccountPrivacy> {
  late AccountPrivacyProvider accountPrivacyProvider;

  String? strDeviceType, strDeviceToken;
  @override
  void initState() {
    super.initState();
    accountPrivacyProvider = Provider.of<AccountPrivacyProvider>(
      context,
      listen: false,
    );
    _getDeviceToken();
  }

  void _getDeviceToken() {
    try {
      if (Platform.isAndroid) {
        strDeviceType = "1";
      } else {
        strDeviceType = "2";
      }
      strDeviceToken = OneSignal.User.pushSubscription.id;
    } catch (e) {
      printLog("_getDeviceToken Exception ===> $e");
    }
  }

  @override
  void dispose() {
    accountPrivacyProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(
        context,
        "account_privacy",
        true,
        centerTitle: false,
      ),
      body: Consumer<AccountPrivacyProvider>(
        builder: (context, accountPrivacyProvider, child) {
          final isActive = Constant.isPrivate == "1"
              ? true
              : accountPrivacyProvider.isPrivate;
          return Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                  child: Column(
                    crossAxisAlignment: .start,
                    mainAxisAlignment: .start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: MyText(
                              color: white,
                              text: "private_accounts",
                              textalign: TextAlign.left,
                              fontsizeNormal: Dimens.textTitle,
                              multilanguage: true,
                              maxline: 2,
                              fontwaight: FontWeight.w500,
                              overflow: TextOverflow.ellipsis,
                              fontstyle: FontStyle.normal,
                            ),
                          ),
                          Switch(
                            activeThumbColor: black,
                            activeTrackColor: white,
                            value: isActive,
                            onChanged: (value) async {
                              accountPrivacyProvider.setPrivicy(
                                value,
                                strDeviceType,
                                strDeviceToken,
                              );
                            },
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      MyText(
                        color: white,
                        text: "private_desc",
                        textalign: TextAlign.justify,
                        fontsizeNormal: Dimens.textMedium,
                        multilanguage: true,
                        maxline: 10,
                        fontwaight: FontWeight.w500,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                      SizedBox(height: 2),
                      MyText(
                        color: colorAccent,
                        text: "learn_more",
                        textalign: TextAlign.justify,
                        fontsizeNormal: Dimens.textMedium,
                        multilanguage: true,
                        maxline: 1,
                        fontwaight: FontWeight.w500,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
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
}
