import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io' show Platform;
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/foundation.dart';
import 'package:syfplus/pages/signup.dart';
import '/model/chatmodel/chatusermodel.dart';
import '/pages/normallogin.dart';
import '/utils/dimens.dart';
import '/utils/firebaseconstant.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '/pages/bottombar.dart';
import '/provider/generalprovider.dart';
import '/utils/color.dart';
import '/utils/sharedpre.dart';
import '/utils/utils.dart';
import '/widget/myimage.dart';
import '/widget/mytext.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:crypto/crypto.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  GeneralProvider generalProvider = GeneralProvider();
  SharedPre sharedPre = SharedPre();
  final FirebaseAuth auth = FirebaseAuth.instance;
  final GoogleSignIn googleSignIn = GoogleSignIn.instance;

  String? strDeviceType, strDeviceToken, firebaseId;

  @override
  void initState() {
    super.initState();
    generalProvider = Provider.of<GeneralProvider>(context, listen: false);
    _getDeviceToken();
  }

  Future<void> _getDeviceToken() async {
    // On web, OneSignal is not available; set dummy values and return.
    if (kIsWeb) {
      strDeviceType = "3"; // 3 for web
      strDeviceToken = "web_dummy_token";
      log("Web mode: device token not required");
      return;
    }

    try {
      strDeviceType = Platform.isAndroid ? "1" : "2";

      await OneSignal.User.pushSubscription.optIn();
      await Future.delayed(const Duration(milliseconds: 1400));

      String? id = OneSignal.User.pushSubscription.id;

      if (id != null && id.isNotEmpty) {
        strDeviceToken = id;
        log("Token (immediate): $strDeviceToken");
        return;
      }

      final completer = Completer<String?>();

      OneSignal.User.pushSubscription.addObserver((state) {
        final t = state.current.token;
        final id = state.current.id;
        log("Observer — optedIn: ${state.current.optedIn}, token: $t, id: $id");
        if (id != null && id.isNotEmpty && !completer.isCompleted) {
          completer.complete(id);
        }
      });

      Future.delayed(const Duration(seconds: 6), () {
        if (!completer.isCompleted) {
          completer.complete(null);
          log("Timeout: No device token received");
        }
      });

      strDeviceToken = await completer.future;
      log("Token (async): $strDeviceToken");
    } catch (e) {
      log("_getDeviceToken Exception ===> $e");
      strDeviceToken = null;
    }
  }

  @override
  void dispose() {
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
            bottomValue: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.center,
                  child: MyText(
                    color: white,
                    text: "get_stared",
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textExtraBig,
                    multilanguage: true,
                    maxline: 1,
                    fontwaight: FontWeight.w800,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                ),
                const SizedBox(height: 20),
                _buildButton(
                  () {
                    Utils.navigatePage(context, const SignUP(), "2");
                  },
                  "signup",
                  true,
                  Icons.phone_android,
                  "",
                ),
                const SizedBox(height: 20),
                // Apple Sign‑In only on real iOS devices (not web)
                // if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
                //   _buildButton(
                //     () {
                //       if (!generalprovider.isProgressLoading) {
                //         signInWithApple();
                //       }
                //     },
                //     "sign_with_apple",
                //     false,
                //     null,
                //     "ic_apple.png",
                //   ),
                // const SizedBox(height: 20),
                Row(
                  spacing: 20,
                  children: [
                    Expanded(
                      child: Container(
                        width: MediaQuery.sizeOf(context).width,
                        height: 1,
                        color: black,
                      ),
                    ),
                    MyText(
                      color: white,
                      text: "or",
                      textalign: TextAlign.center,
                      fontsizeNormal: 16,
                      multilanguage: true,
                      maxline: 1,
                      fontwaight: FontWeight.w500,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                    Expanded(
                      child: Container(
                        width: MediaQuery.sizeOf(context).width,
                        height: 1,
                        color: black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                /* Send OTP / Password Login Button */
                InkWell(
                  onTap: () {
                    Utils.navigatePage(context, NormalLogin(), "2");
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
                      text: "sign_with_password",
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
                const SizedBox(height: 10),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildButton(VoidCallback onTap, title, isIcon, iconData, image) {
    return InkWell(
      splashColor: Colors.transparent,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: onTap,
      child: Container(
        width: MediaQuery.of(context).size.width,
        height: 55,
        padding: const EdgeInsets.only(left: 12, right: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: black,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            isIcon == true
                ? Icon(iconData, size: 20, color: colorPrimary)
                : MyImage(width: 27, height: 27, imagePath: image),
            Expanded(
              child: MyText(
                color: white,
                text: title ?? "",
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textTitle,
                multilanguage: true,
                maxline: 1,
                fontwaight: FontWeight.w500,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========================== Google Sign‑In ==========================
  // Future<void> _initGoogleSignIn() async {
  //   // Google Sign‑In on web requires a serverClientId; the rest is handled by the plugin.
  //   try {
  //     await googleSignIn.initialize(serverClientId: Constant.serverClientId);
  //   } catch (e) {
  //     debugPrint("GoogleSignIn initialization failed: $e");
  //   }
  // }

  // Future<void> _gmailLogin() async {
  //   try {
  //     await _initGoogleSignIn();

  //     GoogleSignInAccount? user = await googleSignIn.authenticate(
  //       scopeHint: ['email', 'profile'],
  //     );

  //     if (user == null) return;

  //     if (!mounted) return;
  //     Utils.showProgress(context);

  //     final GoogleSignInAuthentication googleAuth = await user.authentication;
  //     final AuthCredential credential = GoogleAuthProvider.credential(
  //       idToken: googleAuth.idToken,
  //     );

  //     UserCredential userCredential = await auth.signInWithCredential(
  //       credential,
  //     );

  //     firebaseId = userCredential.user?.uid ?? "";
  //     await SharedPre().save("firebaseId", firebaseId);

  //     await checkAndNavigate(
  //       "2",
  //       firebaseId ?? "",
  //       userCredential.user?.email ?? "",
  //     );
  //   } on FirebaseAuthException catch (e) {
  //     printLog('FirebaseAuthException: ${e.code} - ${e.message}');
  //     if (!mounted) return;
  //     Utils().hideProgress(context);
  //     Utils.showSnackbar(context, e.message ?? 'Authentication failed', false);
  //   } catch (e) {
  //     printLog("Google Sign‑In error: $e");
  //     if (!mounted) return;
  //     Utils().hideProgress(context);
  //   }
  // }

  // ========================== Apple Sign‑In ==========================
  String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<User?> signInWithApple() async {
    final rawNonce = generateNonce();
    final nonce = sha256ofString(rawNonce);

    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
        accessToken: appleCredential.authorizationCode,
      );

      final authResult = await auth.signInWithCredential(oauthCredential);

      final firebaseUser = authResult.user;
      final userEmail = firebaseUser?.email ?? '';
      final firebaseId = firebaseUser?.uid ?? '';
      await SharedPre().save("firebaseid", firebaseId);

      await checkAndNavigate("3", firebaseId, userEmail);
    } catch (exception) {
      printLog("Apple Login exception: $exception");
    }
    return null;
  }

  // ========================== Shared Logic ==========================
  Future<void> checkAndNavigate(
    String type,
    String firebaseId,
    String email,
  ) async {
    if (!mounted) return;
    Utils.showProgress(context);
    try {
      await generalProvider.login(
        type,
        firebaseId,
        email,
        "",
        "",
        "",
        "",
        strDeviceType,
        strDeviceToken,
      );

      if (generalProvider.loginModel.status == 200) {
        final lo = generalProvider.loginModel.result?[0];
        if (!mounted) return;
        Utils().hideProgress(context);

        Utils.navigatePage(
          context,
          Bottombar(bottomIndex: 0, userId: lo?.id.toString() ?? "", isAd: "0"),
          "",
        );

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
        if (!mounted) return;
        Utils().hideProgress(context);
        Utils.displaySuccessMotionToast(
          context,
          "error",
          generalProvider.loginModel.message ?? "Login failed",
          false,
        );
      }
    } catch (e) {
      printLog(e.toString());
      if (!mounted) return;
      Utils().hideProgress(context);
      Utils.displaySuccessMotionToast(
        context,
        "error",
        generalProvider.loginModel.message ?? "Something went wrong",
        false,
      );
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
      await docRef.set(chatUser.toJson());
    } else {
      await docRef.update(chatUser.toJson());
    }
  }
}
