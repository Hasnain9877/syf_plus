import 'package:animations/animations.dart';
import 'package:flutter/foundation.dart';
import '../utils/adhelper.dart';
import '/model/introscreenmodel.dart';
import '/model/successmodel.dart';
import '/pages/login.dart';
import '/utils/constant.dart';
import '/utils/sharedpre.dart';
import '/utils/utils.dart';
import 'package:flutter/material.dart';
import '/model/generalsettingmodel.dart';
import '/model/loginmodel.dart';
import '/webservice/apiservice.dart';

class GeneralProvider extends ChangeNotifier {
  SharedPre sharedPre = SharedPre();
  GeneralsettingModel generalSettingModel = GeneralsettingModel();
  IntroScreenModel introScreenModel = IntroScreenModel();
  LoginModel loginModel = LoginModel();
  bool socoalLoading = false;
  SuccessModel successModel = SuccessModel();
  bool loading = false;
  bool isProgressLoading = false;
  int duration = 0;
  bool isChange = false;

  /* Bottom bar index */
  int? currentIndex = 0;

  void setCurrent(dynamic index) {
    currentIndex = index;
    notifyListeners();
  }

  void onItemTapped(BuildContext context, int value) async {
    // AdHelper.showFullscreenAd(context, Constant.interstialAdType, () async {
    bool? result;
    if (Constant.userID == null && (value == 2 || value == 3 || value == 4)) {
      result = await Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (_, animation, secondaryAnimation) => Login(),
          transitionDuration: Duration(milliseconds: 250),
          transitionsBuilder: (_, animation, secondaryAnimation, child) {
            return FadeThroughTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              child: child,
            );
          },
        ),
      );

      if (result == true) {
        setCurrent(0);
      }
      notifyListeners();
    } else {
      setCurrent(value);
    }
    // });
  }

  void providerNoti() {
    notifyListeners();
  }

  Future<void> getGeneralsetting(BuildContext context) async {
    try {
      loading = true;

      generalSettingModel = await ApiService().generalsetting();
      if (generalSettingModel.status == 200 &&
          generalSettingModel.result != null) {
        final saveFutures = <Future<void>>[];
        for (var i = 0; i < (generalSettingModel.result?.length ?? 0); i++) {
          final key = generalSettingModel.result?[i].key.toString() ?? "";
          final value = generalSettingModel.result?[i].value.toString() ?? "";
          saveFutures.add(sharedPre.save(key, value));
        }
        await Future.wait(saveFutures);

        final List<Future<String?>> readFutures = [
          sharedPre.read('userid')!,
          sharedPre.read('firebaseid')!,
          sharedPre.read('email')!,
          sharedPre.read('isAdsFree')!,
          sharedPre.read('isDownload')!,
          sharedPre.read('fullname')!,
          sharedPre.read('channelname')!,
          sharedPre.read('image')!,
          sharedPre.read('userIsBuy')!,
          sharedPre.read('isVerified')!,
          sharedPre.read('isPrivate')!,
          sharedPre.read('minimum_followers')!,
          sharedPre.read('isSubscription')!,
          sharedPre.read('userFollowers')!,
          sharedPre.read('isEligible')!,
          sharedPre.read('isSubscribed')!,
          sharedPre.read('company_name')!,
          sharedPre.read('company_logo')!,
          sharedPre.read('app_version')!,
        ];

        final results = await Future.wait(readFutures);

        // 3. Assign results to constants
        Constant.userID = results[0];
        Constant.firebaseId = results[1];
        Constant.email = results[2];
        Constant.isAdsfree = results[3];
        Constant.isDownload = results[4];
        Constant.fullName = results[5];
        Constant.channelName = results[6];
        Constant.userImage = results[7];
        Constant.isBuy = results[8];
        Constant.isVerified = results[9];
        Constant.isPrivate = results[10];
        Constant.minimumFollowers = results[11];
        Constant.isSubscription = results[12];
        Constant.userFollowers = results[13];
        Constant.isEligible = results[14];
        Constant.isSubscribed = results[15];
        Constant.companyName = results[16];
        Constant.companyLogo = results[17];
        Constant.appVersion = results[18];

        if (context.mounted && !kIsWeb) {
          AdHelper.getAds(context);
        }
        Utils.getCurrencySymbol();
        await Utils.saveLiveStreamARKey();
        printLog("My Firebase id ${Constant.firebaseId}");
      }
    } catch (e) {
      debugPrint("Error in getGeneralsetting: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> getIntroPages() async {
    try {
      introScreenModel = await ApiService().getOnboardingScreen();
    } catch (e) {
      debugPrint("Error in getIntroPages: $e");
      // Leave introScreenModel at its default (empty) state so the splash
      // can still proceed to the main screen on network failure.
    } finally {
      notifyListeners();
    }
  }

  Future<void> login(
    String type,
    firebaseId,
    email,
    password,
    contryCode,
    mobile,
    countryName,
    devicetype,
    devicetoken,
  ) async {
    setLoading(true);
    loginModel = await ApiService().login(
      type,
      firebaseId,
      email,
      password,
      contryCode,
      mobile,
      countryName,
      devicetype,
      devicetoken,
    );
    setLoading(false);
  }

  Future<void> getRegistration(
    String firebaseId,
    fullName,
    email,
    password,
    countrycode,
    mobile,
    countryName,
    devicetype,
    devicetoken,
  ) async {
    setLoading(true);
    loginModel = await ApiService().registration(
      firebaseId,
      fullName,
      email,
      password,
      countrycode,
      mobile,
      countryName,
      devicetype,
      devicetoken,
    );
    setLoading(false);
  }

  void setLoading(dynamic loading) {
    isProgressLoading = loading;
    notifyListeners();
  }

  Future<void> getChangePassword(dynamic password, confirmPassword) async {
    setChangePassword(true);
    successModel = await ApiService().changePassword(password, confirmPassword);
    setChangePassword(false);
  }

  void setChangePassword(bool isLoding) {
    isChange = isLoding;
    notifyListeners();
  }
  /* Web App Methods */

  /* Reward Ads Methods */

  void clearProvider() {
    currentIndex = 0;
  }

  void clearLoginProvider() {
    introScreenModel = IntroScreenModel();
    loginModel = LoginModel();
    isProgressLoading = false;
    loading = false;
  }
}
