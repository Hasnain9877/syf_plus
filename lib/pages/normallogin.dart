import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/gestures.dart';
import '/model/chatmodel/chatusermodel.dart';
import '/pages/bottombar.dart';
import '/pages/signup.dart';
import '/provider/generalprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/firebaseconstant.dart';
import '/utils/sharedpre.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';
import 'forgot_password_screen.dart';
import 'privacy_policy_screens/privacy_policy_screen.dart';
import 'privacy_policy_screens/terms_screen.dart';

class NormalLogin extends StatefulWidget {
  const NormalLogin({super.key});

  @override
  State<NormalLogin> createState() => _NormalLoginState();
}

class _NormalLoginState extends State<NormalLogin> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool obscureTextPassword = true;
  GeneralProvider generalProvider = GeneralProvider();
  String? strDeviceType, strDeviceToken, firebaseId;

  SharedPre sharedPre = SharedPre();
  bool _termsAccepted = false;

  @override
  void initState() {
    super.initState();
    generalProvider = Provider.of<GeneralProvider>(context, listen: false);
    _getDeviceToken();
    if (Constant.isDemoMode == true) {
      emailController.text = "demo@gmail.com";
      passwordController.text = "123456";
    }
  }

  Future<void> _getDeviceToken() async {
    try {
      strDeviceType = Platform.isAndroid ? "1" : "2";

      await OneSignal.User.pushSubscription.optIn();
      await Future.delayed(const Duration(milliseconds: 1400));

      // ✅ Use token, not id
      // String? token = OneSignal.User.pushSubscription.token;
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
    } catch (e) {
      log("_getDeviceToken Exception ===> $e");
      strDeviceToken = null;
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    generalProvider.clearLoginProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      body: Utils.loginPageUi(
        context: context,
        bottomValue: 14,
        child: Consumer<GeneralProvider>(
          builder: (context, generalprovider, child) {
            return Column(
              children: [
                MyText(
                  color: white,
                  text: "login",
                  textalign: TextAlign.center,
                  fontsizeNormal: Dimens.textExtraBig,
                  multilanguage: true,
                  maxline: 1,
                  fontwaight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
                SizedBox(height: 20),
                emailAndpassword(),
                SizedBox(height: 8),
                _termsAndPrivacyRow(),
                SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    if (!_termsAccepted) {
                      Utils.displaySuccessMotionToast(
                        context,
                        "error",
                        "Please accept the Terms and Privacy Policy.",
                        false,
                      );
                      return;
                    }
                    bool isValid = EmailValidator.validate(
                      emailController.text,
                    );
                    if (emailController.text.isEmpty) {
                      Utils.displaySuccessMotionToast(
                        context,
                        "info",
                        "email_required",
                        true,
                      );
                    } else if (!isValid) {
                      Utils.displaySuccessMotionToast(
                        context,
                        "info",
                        "email_valid",
                        true,
                      );
                    } else if (passwordController.text.isEmpty) {
                      Utils.displaySuccessMotionToast(
                        context,
                        "info",
                        "passwored_required",
                        true,
                      );
                    } else if (passwordController.text.length < 6) {
                      Utils.displaySuccessMotionToast(
                        context,
                        "info",
                        "password_lenght",
                        true,
                      );
                    } else {
                      firebaseLogin(
                        emailController.text,
                        passwordController.text,
                      );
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
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    Utils.navigatePage(context, const ForgotPassword(), "2");
                  },
                  child: MyText(
                    color: colorPrimary,
                    text: "forgot_password",
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textTitle,
                    multilanguage: true,
                    maxline: 1,
                    fontwaight: FontWeight.w400,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                ),
                const SizedBox(height: 20),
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
                goingRegister(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _termsAndPrivacyRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Checkbox(
          value: _termsAccepted,
          onChanged: (value) {
            setState(() {
              _termsAccepted = value ?? false;
            });
          },
          activeColor: colorPrimary,
          checkColor: Colors.white,
          side: BorderSide(color: Colors.grey.shade400),
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.inter(
                fontSize: Dimens.textSmall,
                color: Colors.white70,
                fontWeight: FontWeight.w400,
              ),
              children: [
                TextSpan(text: "I agree to the "),
                TextSpan(
                  text: "Terms and Conditions",
                  style: GoogleFonts.inter(
                    color: colorPrimary,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TermsScreen()),
                      );
                    },
                ),
                TextSpan(text: " and "),
                TextSpan(
                  text: "Privacy Policy",
                  style: GoogleFonts.inter(
                    color: colorPrimary,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PrivacyPolicyScreen(),
                        ),
                      );
                    },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget emailAndpassword() {
    return Column(
      mainAxisAlignment: .spaceEvenly,
      crossAxisAlignment: .center,
      children: [
        /* Email */
        TextFormField(
          autofillHints: const [AutofillHints.email],
          obscureText: false,
          keyboardType: TextInputType.emailAddress,
          controller: emailController,
          textInputAction: TextInputAction.next,
          cursorColor: white,
          style: GoogleFonts.inter(
            fontSize: Dimens.textMedium,
            fontStyle: FontStyle.normal,
            color: white,
            letterSpacing: 1,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.email, size: 25, color: white),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            hintStyle: Utils.googleFontStyle(
              4,
              Dimens.textMedium,
              FontStyle.normal,
              white,
              FontWeight.w500,
            ),
            fillColor: black,
            filled: true,
            hintText: "Email Address",
          ),
        ),
        const SizedBox(height: 25),
        /* Password */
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
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            hintStyle: Utils.googleFontStyle(
              4,
              Dimens.textMedium,
              FontStyle.normal,
              white,
              FontWeight.w500,
            ),
            fillColor: black,
            filled: true,
            hintText: "Password",
          ),
        ),
      ],
    );
  }

  Widget goingRegister() {
    return InkWell(
      onTap: () {
        Utils.navigatePage(context, const SignUP(), "1");
      },
      child: Row(
        mainAxisAlignment: .center,
        crossAxisAlignment: .center,
        children: [
          MyText(
            color: white,
            text: "donthaveanccount",
            fontsizeNormal: Dimens.textMedium,
            maxline: 1,
            fontwaight: FontWeight.w500,
            overflow: TextOverflow.ellipsis,
            textalign: TextAlign.center,
            fontstyle: FontStyle.normal,
            multilanguage: true,
          ),
          const SizedBox(width: 5),
          MyText(
            color: colorPrimary,
            text: "signup",
            fontsizeNormal: Dimens.textTitle,
            maxline: 1,
            fontwaight: FontWeight.w600,
            overflow: TextOverflow.ellipsis,
            textalign: TextAlign.center,
            fontstyle: FontStyle.normal,
            multilanguage: true,
          ),
        ],
      ),
    );
  }

  Future<void> checkAndNavigate() async {
    if (!mounted) return;

    try {
      await generalProvider.login(
        "4",
        firebaseId ?? "",
        emailController.text.toString(),
        passwordController.text.toString(),
        "",
        "",
        "",
        strDeviceType,
        strDeviceToken,
      );
      if (!mounted) return;
      if (generalProvider.loginModel.status == 200) {
        final lo = generalProvider.loginModel.result?[0];
        if (!mounted) return;

        Utils().hideProgress(context);

        Utils.navigatePage(
          context,
          Bottombar(bottomIndex: 0, userId: lo?.id.toString() ?? "", isAd: "0"),
          "",
        );
        /* Save Data */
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
          generalProvider.loginModel.message ?? "",
          false,
        );
      }
    } catch (e) {
      if (!mounted) return;

      Utils.displaySuccessMotionToast(
        context,
        "error",
        generalProvider.loginModel.message ?? "",
        false,
      );
    }
  }

  Future<void> firebaseLogin(String email, String password) async {
    try {
      Utils.showProgress(context);
      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      final user = userCredential.user!;
      firebaseId = user.uid;
      await SharedPre().save("firebaseid", firebaseId);

      // Email verification disabled – skip check and verification screen
      // Directly proceed to checkAndNavigate
      await checkAndNavigate();

      /*
      // Check email verification
      if (!user.emailVerified) {
        // Send verification email
        await user.sendEmailVerification();
        if (!mounted) return;
        // Show verification screen
        final verified = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => EmailVerificationScreen(
              email: email,
              password: password,
              isFromSignUp: false,
            ),
          ),
        );
        if (verified == true) {
          // After verification, reload user and proceed
          await user.reload();
          final updatedUser = FirebaseAuth.instance.currentUser;
          if (updatedUser != null && updatedUser.emailVerified) {
            await checkAndNavigate();
          } else {
            // fallback – still not verified? maybe resend
            if (mounted) {
              Utils.displaySuccessMotionToast(
                context,
                "error",
                "Email not verified. Please try again.",
                false,
              );
            }
          }
        }
        return;
      }

      await checkAndNavigate();
      */
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        Utils.displaySuccessMotionToast(
          context,
          "error",
          e.message ?? "Invalid credentials",
          false,
        );
        // final userCredential = await FirebaseAuth.instance
        //     .createUserWithEmailAndPassword(email: email, password: password);
        // final user = userCredential.user!;
        // Email verification disabled – no verification email sent
        // await user.sendEmailVerification();
        // firebaseId = user.uid;
        // await SharedPre().save("firebaseid", firebaseId);

        // Directly proceed to checkAndNavigate after auto‑registration
        // await checkAndNavigate();

        /* Original verification flow commented out
        if (!mounted) return;
        final verified = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => EmailVerificationScreen(
              email: email,
              password: password,
              isFromSignUp: true,
            ),
          ),
        );
        if (verified == true) {
          await user.reload();
          if (user.emailVerified) {
            await checkAndNavigate();
          }
        }
        */
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        Utils.displaySuccessMotionToast(
          context,
          "error",
          e.message ?? "Invalid credentials",
          false,
        );
      } else {
        if (!mounted) return;
        Utils.displaySuccessMotionToast(
          context,
          "error",
          e.message ?? "Firebase error",
          false,
        );
      }
    } finally {
      Utils().hideProgress(context);
    }
  }

  Future<void> _createOrUpdateFirebaseUser(dynamic userResultData) async {
    final docRef = FirebaseFirestore.instance
        .collection(FirestoreConstants.pathUserCollection)
        .doc(firebaseId);

    final doc = await docRef.get();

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

    if (!doc.exists) {
      // ✅ Create new Firebase user
      await docRef.set(chatUser.toJson());
    } else {
      // ✅ Update existing Firebase user
      await docRef.update(chatUser.toJson());
    }
  }
}
