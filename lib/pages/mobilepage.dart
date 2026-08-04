import 'dart:io';

import '/pages/otp.dart';
import '/provider/generalprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/sharedpre.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:provider/provider.dart';

class MobilePage extends StatefulWidget {
  const MobilePage({super.key});

  @override
  State<MobilePage> createState() => _MobilePageState();
}

class _MobilePageState extends State<MobilePage> {
  late GeneralProvider generalProvider;
  SharedPre sharedPre = SharedPre();
  final FirebaseAuth auth = FirebaseAuth.instance;
  final numberController = TextEditingController();
  int? forceResendingToken;
  String? verificationId;
  String mobilenumber = "", countrycode = "", countryname = "";
  File? mProfileImg;
  ValueNotifier<bool> senOtp = ValueNotifier(false);
  bool isagreeCondition = false;

  @override
  void initState() {
    super.initState();
    generalProvider = Provider.of<GeneralProvider>(context, listen: false);

    if (Constant.isDemoMode) {
      numberController.text = "9898989898";
      countrycode = Constant.initialCountryCode;
      countryname = Constant.initialCountryName;
      mobilenumber = "${Constant.initialCountryCode} 9898989898";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      body: Consumer<GeneralProvider>(
        builder: (context, generalprovider, child) {
          return Utils.loginPageUi(
            context: context,
            bottomValue: 140,
            child: Column(
              crossAxisAlignment: .start,
              children: [
                MyText(
                  color: white,
                  text: "mobile_number",
                  textalign: TextAlign.center,
                  fontsizeNormal: Dimens.textExtraBig,
                  multilanguage: true,
                  maxline: 1,
                  fontwaight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
                SizedBox(height: 20),
                /* Send OTP Continue Button Text  */
                IntlPhoneField(
                  disableLengthCheck: true,
                  textAlignVertical: TextAlignVertical.center,
                  cursorColor: white,
                  autovalidateMode: AutovalidateMode.disabled,
                  controller: numberController,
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
                    mobilenumber = phone.completeNumber;
                    countryname = phone.countryISOCode;
                    countrycode = phone.countryCode;
                  },
                  onCountryChanged: (country) {
                    countryname = country.code.replaceAll('+', '');
                    countrycode = "+${country.dialCode.toString()}";
                  },
                ),

                const SizedBox(height: 20),

                /* Send OTP Continue Button Text  */
                ValueListenableBuilder(
                  valueListenable: senOtp,

                  builder: (context, value, child) {
                    return Center(
                      child: GestureDetector(
                        onTap: () {
                          if (value) {
                            return;
                          }
                          if (numberController.text.toString().isEmpty) {
                            Utils.displaySuccessMotionToast(
                              context,
                              "info",
                              "pleaseenteryourmobilenumber",
                              true,
                            );
                          } else {
                            debugPrint("mobilenumber==> $mobilenumber");
                            codeSend();
                          }
                        },
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 600),
                          width: value
                              ? 100
                              : MediaQuery.of(context).size.width,
                          height: 55,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colorPrimary,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: value
                              ? CircularProgressIndicator(color: white)
                              : MyText(
                                  color: white,
                                  text: "continue",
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
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> codeSend() async {
    senOtp.value = true;
    printLog("mobilenumber ==$mobilenumber");
    // Utils.showProgress(context, prDialog);
    await phoneSignIn(phoneNumber: mobilenumber);

    // if (!mounted) return;
    // await Utils().hideProgress(context);
  }

  Future<void> phoneSignIn({required String phoneNumber}) async {
    printLog("phoneSignIn called with number: $phoneNumber");
    try {
      forceResendingToken = null;
      await auth.verifyPhoneNumber(
        timeout: const Duration(seconds: 60),
        phoneNumber: phoneNumber,
        forceResendingToken: forceResendingToken,
        verificationCompleted: (PhoneAuthCredential authCredential) {
          printLog("Verification completed: ${authCredential.smsCode}");
          senOtp.value = false;
          _onVerificationCompleted(authCredential);
        },
        verificationFailed: (FirebaseAuthException exception) {
          printLog(
            "Verification failed: ${exception.code} - ${exception.message}",
          );
          senOtp.value = false;
          _onVerificationFailed(exception);
        },
        codeSent: (String verificationId, int? forceResendingToken) {
          printLog("Code sent: verificationId=$verificationId");
          senOtp.value = false;
          _onCodeSent(verificationId, forceResendingToken);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          printLog("Auto retrieval timeout: $verificationId");
          senOtp.value = false;
          _onCodeTimeout(verificationId);
        },
      );
      printLog("verifyPhoneNumber executed successfully");
    } catch (e) {
      senOtp.value = false;
      printLog("Error in phoneSignIn: $e");
    }
  }

  Future<void> _onVerificationCompleted(
    PhoneAuthCredential authCredential,
  ) async {
    printLog("verification completed ======> ${authCredential.smsCode}");
    User? user = FirebaseAuth.instance.currentUser;
    printLog("user phoneNumber =====> ${user?.phoneNumber}");
  }

  Future<void> _onVerificationFailed(FirebaseAuthException exception) async {
    if (exception.code == 'invalid-phone-number') {
      printLog("The phone number entered is invalid!");
      Utils.showSnackbar(context, "invalidphonenumber", true);
      // await Utils().hideProgress(context);
    }
  }

  Future<void> _onCodeSent(
    String verificationId,
    int? forceResendingToken,
  ) async {
    this.verificationId = verificationId;
    this.forceResendingToken = forceResendingToken;
    printLog("verificationId =======> $verificationId");
    printLog("resendingToken =======> ${forceResendingToken.toString()}");
    printLog("code sent");
    Utils.showSnackbar(context, "coderesendsuccessfully", true);
    // await Utils().hideProgress(context);
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Otp(
          fullnumber: mobilenumber,
          countrycode: countrycode,
          countryName: countryname,
          number: numberController.text,
          verificationId: verificationId,
          forceResendingToken: forceResendingToken ?? 0,
        ),
      ),
    );
  }

  Future<Null> _onCodeTimeout(String verificationId) async {
    printLog("_onCodeTimeout verificationId =======> $verificationId");
    this.verificationId = verificationId;
    if (!mounted) return;
    Utils().hideProgress(context);

    return null;
  }
}
