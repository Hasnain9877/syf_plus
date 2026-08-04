import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/gestures.dart';
import '/model/chatmodel/chatusermodel.dart';
import '/pages/bottombar.dart';
import '/pages/normallogin.dart';
import '/provider/generalprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/webservice/apiservice.dart';
import '/utils/firebaseconstant.dart';
import '/utils/sharedpre.dart';
import '/utils/utils.dart';
import '/widget/myimage.dart';
import '/widget/mytext.dart';
import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';

import 'privacy_policy_screens/privacy_policy_screen.dart';
import 'privacy_policy_screens/terms_screen.dart';

class SignUP extends StatefulWidget {
  const SignUP({super.key});

  @override
  State<SignUP> createState() => _SignUPState();
}

class _SignUPState extends State<SignUP> {
  TextEditingController nameController = TextEditingController();
  TextEditingController numberController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confPasswordController = TextEditingController();
  bool obscureTextPassword = true;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool obscureText2Password = true;
  String? countryCode, countryName, phoneNumber, firebaseId;

  final _formKey = GlobalKey<FormState>();

  bool _termsAccepted = false;

  GeneralProvider generalProvider = GeneralProvider();
  String? strDeviceType, strDeviceToken;

  @override
  void initState() {
    super.initState();
    generalProvider = Provider.of<GeneralProvider>(context, listen: false);
    _getDeviceToken();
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
        // ✅ Use token, not id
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
    nameController.dispose();
    numberController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confPasswordController.dispose();
    generalProvider.clearLoginProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: appbgcolor,
        body: Consumer<GeneralProvider>(
          builder: (context, generalprovider, child) {
            // Get the height of the keyboard from MediaQuery
            final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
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
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.25,
                  left: 14,
                  right: 14,
                  bottom: 14 + keyboardHeight,
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    decoration: BoxDecoration(
                      color: colorPrimaryDark,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            Align(
                              alignment: Alignment.center,
                              child: MyText(
                                color: white,
                                text: "signup",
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
                            emailAndpassword(),
                            const SizedBox(height: 8),
                            _termsAndPrivacyRow(),
                            const SizedBox(height: 12),
                            InkWell(
                              splashColor: transparent,
                              focusColor: transparent,
                              hoverColor: transparent,
                              highlightColor: transparent,
                              onTap: () {
                                if (!_termsAccepted) {
                                  Utils.displaySuccessMotionToast(
                                    context,
                                    "error",
                                    "Please accept the Terms and Privacy Policy.",
                                    false,
                                  );
                                  return;
                                }
                                if (_formKey.currentState!.validate()) {
                                  firebaseRegister(
                                    emailController.text,
                                    passwordController.text,
                                  );
                                }
                              },
                              child: Align(
                                alignment: Alignment.center,
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 400),
                                  width: generalProvider.isProgressLoading
                                      ? 100
                                      : MediaQuery.of(context).size.width,
                                  height: 55,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: colorPrimary,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: generalProvider.isProgressLoading
                                      ? Utils.pageLoader(context)
                                      : MyText(
                                          color: white,
                                          text: "signup",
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
                            ),
                            const SizedBox(height: 20),
                            goingRegister(),
                          ],
                        ),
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
                      if (Navigator.canPop(context)) {
                        Navigator.of(context).pop();
                      }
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
      spacing: 20,
      children: [
        /* Name */
        TextFormField(
          autofillHints: const [AutofillHints.email],
          obscureText: false,
          validator: (value) {
            if ((value ?? "").isEmpty) {
              return Locales.string(context, "full_name_required");
            }
            return null;
          },
          keyboardType: TextInputType.text,
          controller: nameController,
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
            prefixIcon: const Icon(Icons.person, size: 25, color: white),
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
            hintText: "Name",
          ),
        ),
        /* Email */
        TextFormField(
          autofillHints: const [AutofillHints.email],
          obscureText: false,
          validator: (value) {
            bool isValid = EmailValidator.validate(value ?? "");
            if ((value ?? "").isEmpty) {
              return Locales.string(context, "email_required");
            } else if (!isValid) {
              return Locales.string(context, 'email_valid');
            }
            return null;
          },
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
        /* Mobile number */
        phoneFiled(),
        /* Password */
        TextFormField(
          autofillHints: const [AutofillHints.password],
          obscureText: obscureTextPassword,
          keyboardType: TextInputType.text,
          controller: passwordController,
          validator: (value) {
            if ((value ?? "").isEmpty) {
              return Locales.string(context, "passwored_required");
            } else if ((value ?? "").length < 6) {
              return Locales.string(context, "password_lenght");
            }
            return null;
          },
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
        /* Confirm Password */
        TextFormField(
          autofillHints: const [AutofillHints.password],
          obscureText: obscureText2Password,
          keyboardType: TextInputType.text,
          controller: confPasswordController,
          textInputAction: TextInputAction.done,
          validator: (value) {
            if ((value ?? "").isEmpty) {
              return Locales.string(context, "conpassword");
            } else if (value != passwordController.text) {
              return Locales.string(context, "not_same");
            }
            return null;
          },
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
            hintText: "Confirm Password",
          ),
        ),
      ],
    );
  }

  Widget phoneFiled() {
    return IntlPhoneField(
      disableLengthCheck: true,
      textAlignVertical: TextAlignVertical.center,
      cursorColor: white,
      controller: numberController,
      validator: (phone) {
        if (phone == null || phone.number.isEmpty) {
          return Locales.string(context, "phone_number_required");
        }
        return null;
      },
      style: Utils.googleFontStyle(
        4,
        Dimens.textTitle,
        FontStyle.normal,
        white,
        FontWeight.w500,
      ),
      showCountryFlag: false,
      showDropdownIcon: false,
      initialCountryCode: Constant.initialCountryName,
      dropdownTextStyle: Utils.googleFontStyle(
        4,
        Dimens.textTitle,
        FontStyle.normal,
        white,
        FontWeight.w500,
      ),
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        errorBorder: OutlineInputBorder(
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
        hintText: "Mobile Number",
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: (phone) {
        countryName = phone.countryISOCode;
        countryCode = phone.countryCode;
        printLog("numberController==> ${numberController.text}");
        printLog('countryCode number==> $countryName');
        printLog('countryISOCode==> $countryCode');
      },
      onCountryChanged: (country) {
        countryName = country.code.replaceAll('+', '');
        countryCode = "+${country.dialCode.toString()}";
        printLog('countryName===> $countryName');
        printLog('countryCode===> $countryCode');
      },
    );
  }

  Widget goingRegister() {
    return InkWell(
      onTap: () {
        Utils.navigatePage(context, NormalLogin(), "1");
      },
      child: Row(
        mainAxisAlignment: .center,
        crossAxisAlignment: .center,
        children: [
          MyText(
            color: white,
            text: "already_have_account",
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
            text: "login",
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

  Future<void> registerApi() async {
    generalProvider.setLoading(true);
    try {
      await generalProvider.getRegistration(
        firebaseId ?? "",
        nameController.text,
        emailController.text,
        passwordController.text,
        countryCode ?? "",
        numberController.text,
        countryName,
        strDeviceType,
        strDeviceToken,
      );
      if (generalProvider.loginModel.status == 200) {
        if (!mounted) return;
        generalProvider.setLoading(false);

        final lo = generalProvider.loginModel.result?[0];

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
          userFollowers: "lo?.followers.toString()",
        );
        // 🔥 Create / Update Firestore user
        await _createOrUpdateFirebaseUser(lo);

        Utils.navigatePage(
          context,
          Bottombar(bottomIndex: 0, userId: lo?.id.toString() ?? "", isAd: "0"),
          "",
        );
      } else {
        generalProvider.setLoading(false);
        await _rollbackFirebaseRegistration();
        if (!mounted) return;
        Utils.displaySuccessMotionToast(context, "error", generalProvider.loginModel.message ?? "", false);
      }
    } catch (e) {
      printLog(e.toString());
      generalProvider.setLoading(false);
      await _rollbackFirebaseRegistration();
      if (!mounted) return;
      Utils.displaySuccessMotionToast(
        context,
        "error",
        generalProvider.loginModel.message ?? "",
        false,
      );
    }
  }

  Future<void> _rollbackFirebaseRegistration() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && user.uid == firebaseId) {
        await user.delete();
      }
    } catch (error) {
      printLog('Firebase registration rollback failed: $error');
    } finally {
      firebaseId = null;
      await SharedPre().save("firebaseid", "");
    }
  }

  Future<void> firebaseRegister(String email, String password) async {
    generalProvider.setLoading(true);
    try {
      // Device registration restrictions are disabled.
    } catch (_) {}

    final User? user = await createUserWithEmailAndPassword(email, password);

    if (user != null) {
      firebaseId = user.uid;
      await SharedPre().save("firebaseid", firebaseId);

      // Email verification disabled
      // await user.sendEmailVerification();

      generalProvider.setLoading(false);

      // Directly call registerApi after registration (no verification)
      await registerApi();

      // The following verification screen code is commented out
      /*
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
          await registerApi();
        } else {
          if (mounted) {
            Utils.displaySuccessMotionToast(
              context,
              "error",
              "Email verification failed. Please try again.",
              false,
            );
          }
        }
      }
      */
    } else {
      generalProvider.setLoading(false);
    }
  }

  Future<User?> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      Utils.displaySuccessMotionToast(
        context,
        "error",
        e.message ?? 'Email already exists',
        false,
      );
      // if (e.code == 'email-already-in-use') {
      //   try {
      //     UserCredential userCredential = await _auth
      //         .signInWithEmailAndPassword(email: email, password: password);
      //     return userCredential.user;
      //   } on FirebaseAuthException catch (e) {
      //     Utils.showSnackbar(
      //       context,
      //       e.message ?? 'Email already exists',
      //       false,
      //     );
      //   }
      // } else {
      //   Utils.showSnackbar(context, e.message ?? 'Email already exists', false);
      // }
      return null;
    } catch (e) {
      Utils.displaySuccessMotionToast(
        context,
        "error",
        'Email already exists',
        false,
      );
      return null;
    }
  }

  /* New  */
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
