import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import '/model/chatmodel/chatusermodel.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/firebaseconstant.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '/pages/bottombar.dart';
import '/utils/color.dart';
import '/utils/sharedpre.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import '../provider/generalprovider.dart';

class Otp extends StatefulWidget {
  final String? fullnumber, countrycode, verificationId, countryName, number;
  final int? forceResendingToken;
  const Otp({
    super.key,
    this.fullnumber,
    this.countrycode,
    this.countryName,
    this.number,
    this.verificationId,
    this.forceResendingToken,
  });

  @override
  State<Otp> createState() => _OtpState();
}

class _OtpState extends State<Otp> {
  final FirebaseAuth auth = FirebaseAuth.instance;
  late GeneralProvider generalProvider;
  SharedPre sharedPre = SharedPre();
  final pinPutController = TextEditingController();
  String? strDeviceType, strDeviceToken;
  bool codeResended = false;
  int? forceResendingToken;
  String? verificationId, firebaseId;
  int resendToken = 0;
  @override
  void initState() {
    super.initState();
    log('Mobile==> ${widget.fullnumber}');
    resendToken = widget.forceResendingToken ?? 0;
    verificationId = widget.verificationId;
    generalProvider = Provider.of<GeneralProvider>(context, listen: false);
    if (Constant.isDemoMode == true) {
      pinPutController.text = "123456";
    }
    _getDeviceToken();
  }

  void _getDeviceToken() {
    if (Platform.isAndroid) {
      strDeviceType = "1";
    } else {
      strDeviceType = "2";
    }
    strDeviceToken = OneSignal.User.pushSubscription.id;
  }

  @override
  void dispose() {
    pinPutController.dispose();
    generalProvider.clearLoginProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      body: Consumer<GeneralProvider>(
        builder: (context, generalprovider, child) {
          return Utils.loginPageUi(
            context: context,
            bottomValue: 40,
            child: Column(
              crossAxisAlignment: .start,
              children: [
                MyText(
                  color: white,
                  text: "pleaseenteryourotp",
                  textalign: TextAlign.center,
                  fontsizeNormal: Dimens.textlargeBig,
                  multilanguage: true,
                  maxline: 2,
                  fontwaight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
                const SizedBox(height: 5),
                MyText(
                  color: white,
                  text: "we have sent an otp to your number",
                  textalign: TextAlign.center,
                  multilanguage: true,
                  fontsizeNormal: Dimens.textMedium,
                  maxline: 2,
                  fontwaight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
                const SizedBox(height: 15),
                MyText(
                  color: white,
                  text: widget.fullnumber.toString(),
                  textalign: TextAlign.center,
                  fontsizeNormal: 14,
                  multilanguage: false,
                  maxline: 2,
                  fontwaight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
                const SizedBox(height: 30),
                Pinput(
                  length: 6,
                  keyboardType: TextInputType.number,
                  controller: pinPutController,
                  textInputAction: TextInputAction.done,
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .center,
                  onCompleted: (value) {
                    if (value.isEmpty) {
                      Utils.displaySuccessMotionToast(
                        context,
                        "error",
                        "pleaseenterotp",
                        true,
                      );
                    } else {
                      if (verificationId == null || verificationId == "") {
                        Utils.displaySuccessMotionToast(
                          context,
                          "error",
                          "otp_not_working",
                          true,
                        );
                        return;
                      }
                      generalProvider.setLoading(true);
                      _checkOTPAndLogin();
                    }
                  },
                  defaultPinTheme: PinTheme(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      border: Border.all(color: colorPrimary, width: 1),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    textStyle: GoogleFonts.roboto(
                      color: white,
                      fontSize: Dimens.textBig,
                      fontStyle: FontStyle.normal,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(height: 30),
                /* Send OTP Continue Button Text  */
                if (generalprovider.isProgressLoading)
                  Center(
                    child: Container(
                      width: 100,
                      height: 55,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colorPrimary,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const CircularProgressIndicator(
                        color: white,
                        strokeWidth: 2,
                      ),
                    ),
                  )
                else
                  InkWell(
                    onTap: () {
                      if (pinPutController.text.toString().isEmpty) {
                        Utils.displaySuccessMotionToast(
                          context,
                          "error",
                          "pleaseenterotp",
                          true,
                        );
                      } else {
                        if (verificationId == null || verificationId == "") {
                          Utils.displaySuccessMotionToast(
                            context,
                            "error",
                            "otp_not_working",
                            true,
                          );

                          return;
                        }
                        generalProvider.setLoading(true);
                        _checkOTPAndLogin();
                      }
                    },
                    child: Container(
                      width: MediaQuery.of(context).size.width,
                      height: 55,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colorPrimary,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: MyText(
                        color: white,
                        text: "login",
                        textalign: TextAlign.center,
                        fontsizeNormal: Dimens.textTitle,
                        maxline: 1,
                        multilanguage: true,
                        fontwaight: FontWeight.w600,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ),
                  ),
                const SizedBox(height: 50),
                Align(
                  alignment: Alignment.center,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      phoneSignIn(phoneNumber: widget.fullnumber ?? "");
                    },
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 70),
                      padding: const EdgeInsets.all(5),
                      child: MyText(
                        color: white,
                        text: "resend",
                        multilanguage: true,
                        fontsizeNormal: Dimens.textTitle,
                        fontwaight: FontWeight.w600,
                        maxline: 1,
                        overflow: TextOverflow.ellipsis,
                        textalign: TextAlign.center,
                        fontstyle: FontStyle.normal,
                      ),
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

  Future<void> phoneSignIn({required String phoneNumber}) async {
    log("================>>Verify Your Mobile Number <<<============");
    await auth.verifyPhoneNumber(
      timeout: const Duration(seconds: 60),
      phoneNumber: phoneNumber,
      forceResendingToken: forceResendingToken,
      verificationCompleted: _onVerificationCompleted,
      verificationFailed: _onVerificationFailed,
      codeSent: _onCodeSent,
      codeAutoRetrievalTimeout: _onCodeTimeout,
    );
  }

  Future<void> _onVerificationCompleted(
    PhoneAuthCredential authCredential,
  ) async {
    printLog("verification completed ======> ${authCredential.smsCode}");
    User? user = FirebaseAuth.instance.currentUser;
    printLog("user phoneNumber =====> ${user?.phoneNumber}");
  }

  void _onVerificationFailed(FirebaseAuthException exception) {
    if (exception.code == 'invalid-phone-number') {
      printLog("The phone number entered is invalid!");
      Utils.showSnackbar(context, "invalidphonenumber", true);
      // await prDialog.hide();
    }
  }

  void _onCodeSent(String verificationId, int? forceResendingToken) {
    this.verificationId = verificationId;
    printLog("verificationId =======> $resendToken");
    resendToken = forceResendingToken ?? 0;

    printLog("resendingToken =======> $resendToken");
    printLog("code sent");
    Utils.showSnackbar(context, "coderesendsuccessfully", true);
  }

  Null _onCodeTimeout(String verificationId) {
    log("_onCodeTimeout verificationId =======> $verificationId");
    this.verificationId = verificationId;
    generalProvider.setLoading(false);
    return null;
  }

  Future<void> _checkOTPAndLogin() async {
    bool error = false;
    UserCredential? userCredential;

    // Create a PhoneAuthCredential with the code
    PhoneAuthCredential? phoneAuthCredential = PhoneAuthProvider.credential(
      verificationId: widget.verificationId ?? "",
      smsCode: pinPutController.text.toString(),
    );

    try {
      userCredential = await auth.signInWithCredential(phoneAuthCredential);
      printLog(
        "_checkOTPAndLogin userCredential =====> ${userCredential.user?.phoneNumber ?? ""}",
      );
    } on FirebaseAuthException catch (e) {
      generalProvider.setLoading(false);
      log("_checkOTPAndLogin error Code =====> ${e.code}");
      if (e.code == 'invalid-verification-code' ||
          e.code == 'invalid-verification-id') {
        if (!mounted) return;

        Utils.displaySuccessMotionToast(context, "error", "otpinvalid", true);
        return;
      } else if (e.code == 'session-expired') {
        if (!mounted) return;
        Utils.displaySuccessMotionToast(
          context,
          "info",
          "otpsessionexpired",
          true,
        );

        return;
      } else {
        error = true;
      }
    }

    if (!error && userCredential != null) {
      firebaseId = userCredential.user?.uid ?? "";
      await SharedPre().save("firebaseid", firebaseId);

      printLog("Firebase ID :  ======>>> $firebaseId");

      /* Login api calll */
      _login(
        widget.number.toString(),
        userCredential.user?.uid.toString() ?? "",
      );
    } else {
      if (!mounted) return;
      generalProvider.setLoading(false);
    }
  }

  Future<void> _login(String mobile, String firebaseId) async {
    generalProvider.setLoading(true);
    try {
      await generalProvider.login(
        "1",
        firebaseId,
        "",
        "",
        widget.countrycode,
        mobile,
        widget.countryName,
        strDeviceType ?? "",
        strDeviceToken ?? "",
      );

      if (generalProvider.loginModel.status == 200) {
        final lo = generalProvider.loginModel.result?[0];
        if (!mounted) return;
        generalProvider.setLoading(false);

        Utils.navigatePage(
          context,
          Bottombar(bottomIndex: 0, userId: lo?.id.toString() ?? "", isAd: "0"),
          "",
        );
        /* Save Users Credentials */
        Utils.saveUserCreds(
          type: lo?.type.toString(),
          userID: lo?.id.toString(),
          firebaseId: lo?.firebaseId.toString(),
          channelName: lo?.userName.toString(),
          fullName: lo?.fullName.toString(),
          email: lo?.email.toString(),
          mobileNumber: lo?.mobileNumber.toString(),
          countrycode: lo?.countryCode.toString(),
          countryname: lo?.countryName.toString(),
          image: lo?.image.toString(),
          deviceType: lo?.deviceType.toString(),
          deviceToken: lo?.deviceToken.toString(),
          userIsBuy: lo?.isBuy.toString(),
          walletBalance: lo?.walletBalance.toString(),
          walletEarning: lo?.walletEarning.toString(),
          isPrivate: lo?.isPrivate.toString(),
          isVerified: lo?.isVerified.toString(),
          isEligible: lo?.isEligible.toString(),
          isSubscription: lo?.isSubscription.toString(),
          userFollowers: lo?.followers.toString() ?? "",
        );

        await _createOrUpdateFirebaseUser(lo);
      } else {
        generalProvider.setLoading(false);
        if (!mounted) return;
        Utils.displaySuccessMotionToast(
          context,
          "error",
          generalProvider.loginModel.message ?? "",
          false,
        );
      }
    } catch (e) {
      generalProvider.setLoading(false);
      printLog("Errrorrrr $e");
      if (!mounted) return;
      Utils.displaySuccessMotionToast(context, "error", e.toString(), false);
    }
  }

  Future<void> _createOrUpdateFirebaseUser(dynamic userResultData) async {
    if (userResultData == null) {
      printLog("❌ userResultData is null, skipping Firestore sync");
      return;
    }
    final docRef = FirebaseFirestore.instance
        .collection(FirestoreConstants.pathUserCollection)
        .doc(firebaseId);

    ChatUserModel chatUser = ChatUserModel(
      id: userResultData?.id.toString() ?? "",
      biodata: userResultData.description ?? "",
      chattingWith: "",
      createdAt: DateTime.now().toIso8601String(),
      pushToken: strDeviceToken ?? "",
      email: userResultData.email ?? "",
      name: userResultData.fullName ?? "",
      photoUrl: userResultData.image ?? "",
      userid: firebaseId ?? "",
      status: FirestoreConstants.statusPending,
      updatedAt: DateTime.now().toIso8601String(),
      mobileNumber:
          "${userResultData.countryCode ?? ""} ${userResultData.mobileNumber ?? ""}",
      userName: userResultData.userName ?? "",
    );
    final doc = await docRef.get();
    if (!doc.exists) {
      // ✅ Create new Firebase user
      await docRef.set(chatUser.toJson());
    } else {
      // ✅ Update existing Firebase user
      await docRef.update(chatUser.toJson());
    }
  }
}
