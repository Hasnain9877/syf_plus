import 'dart:io';

import '/provider/generalprovider.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  bool obscureTextPassword = true;
  bool obscureText2Password = true;
  TextEditingController passwordController = TextEditingController();
  TextEditingController confPasswordController = TextEditingController();
  String? strDeviceType, strDeviceToken;

  @override
  void initState() {
    super.initState();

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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(
        context,
        "change_password",
        true,
        centerTitle: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Column(
                crossAxisAlignment: .start,
                mainAxisAlignment: .center,
                children: [
                  MyText(
                    text: 'passworddisc',
                    multilanguage: true,
                    maxline: 2,
                    fontsizeNormal: Dimens.textTitle,
                    color: white,
                    fontwaight: FontWeight.w500,
                  ),
                  const SizedBox(height: 20),
                  _passwordFiledData(),
                  const SizedBox(height: 40),
                  btnSendOtp(),
                ],
              ),
            ),
          ),
          Utils.showBannerAd(context),
        ],
      ),
    );
  }

  /* Password field */
  Widget _passwordFiledData() {
    return Column(
      crossAxisAlignment: .start,
      mainAxisAlignment: .start,
      spacing: 10,
      children: [
        /* Password */
        MyText(
          color: white,
          text: "password",
          fontsizeNormal: Dimens.textMedium,
          maxline: 1,
          fontwaight: FontWeight.w500,
          overflow: TextOverflow.ellipsis,
          textalign: TextAlign.center,
          fontstyle: FontStyle.normal,
          multilanguage: true,
        ),
        TextFormField(
          autofillHints: const [AutofillHints.password],
          obscureText: obscureTextPassword,
          keyboardType: TextInputType.text,
          controller: passwordController,
          textInputAction: TextInputAction.done,
          cursorColor: white,
          style: GoogleFonts.inter(
            fontSize: Dimens.textMedium,
            fontStyle: FontStyle.normal,
            color: white,
            letterSpacing: 2.0,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            contentPadding: EdgeInsets.zero,
            prefixIcon: const Icon(Icons.lock, size: 25, color: white),
            suffixIcon: InkWell(
              onTap: () {
                setState(() {
                  obscureTextPassword = !obscureTextPassword;
                });
              },
              child: Container(
                width: 25,
                height: 25,
                alignment: Alignment.center,
                child: Icon(
                  obscureTextPassword ? Icons.visibility : Icons.visibility_off,
                  color: gray,
                ),
              ),
            ),
            fillColor: black,
            filled: true,
            hintStyle: Utils.googleFontStyle(
              4,
              14,
              FontStyle.normal,
              white,
              FontWeight.w400,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: gray,
                width: 1,
                style: BorderStyle.solid,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: gray,
                width: 1,
                style: BorderStyle.solid,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: gray,
                width: 1,
                style: BorderStyle.solid,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: gray,
                width: 1,
                style: BorderStyle.solid,
              ),
            ),
            hintText: "Password",
          ),
        ),
        const SizedBox(height: 10),
        /* Confirm Password */
        MyText(
          color: white,
          text: "conpassword",
          fontsizeNormal: Dimens.textMedium,
          maxline: 1,
          fontwaight: FontWeight.w500,
          overflow: TextOverflow.ellipsis,
          textalign: TextAlign.center,
          fontstyle: FontStyle.normal,
          multilanguage: true,
        ),
        TextFormField(
          autofillHints: const [AutofillHints.password],
          obscureText: obscureText2Password,
          keyboardType: TextInputType.text,
          controller: confPasswordController,
          textInputAction: TextInputAction.done,
          cursorColor: white,
          style: GoogleFonts.inter(
            fontSize: Dimens.textMedium,
            fontStyle: FontStyle.normal,
            color: white,
            letterSpacing: 2.0,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            contentPadding: EdgeInsets.zero,
            prefixIcon: const Icon(Icons.lock, size: 25, color: white),
            suffixIcon: InkWell(
              onTap: () {
                setState(() {
                  obscureText2Password = !obscureText2Password;
                });
              },
              child: Container(
                width: 25,
                height: 25,
                alignment: Alignment.center,
                child: Icon(
                  obscureText2Password
                      ? Icons.visibility
                      : Icons.visibility_off,
                  color: gray,
                ),
              ),
            ),
            fillColor: black,
            filled: true,
            hintStyle: Utils.googleFontStyle(
              4,
              14,
              FontStyle.normal,
              white,
              FontWeight.w400,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: gray,
                width: 1,
                style: BorderStyle.solid,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: gray,
                width: 1,
                style: BorderStyle.solid,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: gray,
                width: 1,
                style: BorderStyle.solid,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: gray,
                width: 1,
                style: BorderStyle.solid,
              ),
            ),
            hintText: "Confirm Password",
          ),
        ),
      ],
    );
  }

  Widget btnSendOtp() {
    return Consumer<GeneralProvider>(
      builder: (context, generalProvider, child) {
        return Center(
          child: InkWell(
            splashColor: transparent,
            focusColor: transparent,
            highlightColor: transparent,
            hoverColor: transparent,
            onTap: () async {
              if (passwordController.text.isEmpty) {
                return Utils.displaySuccessMotionToast(
                  context,
                  "info",
                  "passwored_required",
                  true,
                );
              } else if (passwordController.text.length < 6) {
                return Utils.displaySuccessMotionToast(
                  context,
                  "info",
                  "password_lenght",
                  true,
                );
              } else if (confPasswordController.text.isEmpty) {
                return Utils.displaySuccessMotionToast(
                  context,
                  "info",
                  "conpassword",
                  true,
                );
              } else if (confPasswordController.text !=
                  passwordController.text) {
                return Utils.displaySuccessMotionToast(
                  context,
                  "info",
                  "not_same",
                  true,
                );
              } else {
                try {
                  generalProvider.setChangePassword(true);
                  await generalProvider.getChangePassword(
                    passwordController.text.toString(),
                    confPasswordController.text.toString(),
                  );
                  if (!context.mounted) return;
                  if (generalProvider.successModel.status == 200) {
                    generalProvider.setChangePassword(false);
                    Utils.displaySuccessMotionToast(
                      context,
                      "success",
                      generalProvider.successModel.message ?? "",
                      false,
                    );
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  } else {
                    generalProvider.setChangePassword(false);
                    Utils.displaySuccessMotionToast(
                      context,
                      "error",
                      generalProvider.successModel.message ?? "",
                      false,
                    );
                  }
                } catch (e) {
                  generalProvider.setChangePassword(false);
                  Utils.displaySuccessMotionToast(
                    context,
                    "error",
                    e.toString(),
                    false,
                  );
                }
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              clipBehavior: Clip.antiAliasWithSaveLayer,
              curve: Curves.bounceInOut,
              width: generalProvider.isChange
                  ? 100
                  : MediaQuery.of(context).size.width,
              height: 45,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: blackFeed,
                borderRadius: BorderRadius.circular(10),
              ),
              child: generalProvider.isChange
                  ? const SizedBox(
                      width: 25,
                      height: 25,
                      child: CircularProgressIndicator(
                        color: white,
                        strokeWidth: 2,
                      ),
                    )
                  : MyText(
                      color: white,
                      text: "continue",
                      fontsizeNormal: 16,
                      fontwaight: FontWeight.w600,
                      maxline: 1,
                      multilanguage: true,
                      overflow: TextOverflow.ellipsis,
                      textalign: TextAlign.center,
                      fontstyle: FontStyle.normal,
                    ),
            ),
          ),
        );
      },
    );
  }
}
