class Constant {
  /* Dev Url  */
  static const String baseurl = 'https://sautiyafaraja.com/public/api/';
  static const String videoBaseUrl = 'https://video.sautiyafaraja.com/api/';
  static const String syfPayBaseUrl = 'https://syfpay.syfplus.com/api/';
  static const String eventsBaseUrl = '${baseurl}events/';

  static String socketUrl = "https://socket.sautiyafaraja.com";

  static String appName = "Syf Plus ";
  static String appPackageName = "com.sauti.faraja";

  static String serverClientId =
      'YOUR_SERVER_CLIENT_ID.apps.googleusercontent.com';
  static String? googleApikey = "AIzaSyDCJzG51rleynCUmF54az-yyeZgv13X34M";

  static String initialCountryName = "IN";
  static String initialCountryCode = "+91";

  /* SherdPrefrence OneSignal App ID keyId */
  static const String oneSignalAppIdKey =
      "d34ecbf8-9c86-49f3-b631-9f11cc720837";
  static const String oneSignalRestKey =
      "os_v2_app_2nhmx6e4qze7hnrrt4i4y4qig657esgitu5emq4kurlwoqvg2dmzz6jl53s4rxsvvee66l25o7xaacmszudg7wkkf7ylwlqljcmktoq";
  static const String vapIdKey = "vap_id_key";
  /* Compny name and Compny logo */
  static String? companyName = "";
  static String? appVersion = "";
  static String? companyLogo = "";
  // For ChatUser Default img
  static String userPlaceholder =
      "https://i.pinimg.com/564x/5d/69/42/5d6942c6dff12bd3f960eb30c5fdd0f9.jpg";

  /* LiveStream START */
  static String? fakeVideoUrl =
      "http://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4";
  static String? isFake;
  static String? liveAppId;
  static String? liveAppSign;
  static String? liveServerSecret;
  static String kExtraKeyLiveStartAtMs = 'live_start_at_ms';
  static String kExtraKeyLiveStatus = 'live_status';
  static String kExtraKeyPkStatus = 'pk_status'; // 'on' | 'off'
  static String kExtraKeyPkHost = 'pk_host';
  static String kExtraKeyPkPartner = 'pk_partner';

  /* LiveStream END */

  static String? appUrl = "https://www.example.com";

  /* Download config Hive */
  static String hiveDownloadBox = 'DOWNLOADS';

  /* Download config Hive */
  /* Home and Feed Screen  */

  static List tabValue = ["discover", "following", "nearby"];

  /* DeepAR START */
  static String? effectAndroidLicenseKey;
  static String? effectIosLicenseKey;
  /* DeepAR END */

  static int fixFourDigit = 1317;
  static int fixSixDigit = 161613;

  /* Demo / test credentials */
  static bool isDemoMode = false;
  static String demoMobile = "9898989898";
  static String demoOtp = "123456";

  static String? userID;
  static String? firebaseId;
  static String? channelName;
  static String? fullName;
  static String? email;
  static String? userPanelStatus;
  static String? userImage;
  static String? isBuy;
  static String? isPrivate;
  static String? isVerified;
  static String currencySymbol = "";
  static String currency = "";

  static String? isSubscription;
  static String? minimumFollowers;
  static String? userFollowers;
  static String? isEligible;
  static String? isSubscribed;

  static String? isDownload;
  static String? isAdsfree;
  static String? webToken;
  static String? vapId;

  /* DO NOT CHANGE */
  static String? imageFolderPath = "assets/images/";
  static String? videoImagePath = "assets/videoicon/";
  static const assetsEffectPath = "assets/effects/";

  /* Google Admob Ads Type Start */
  static String bannerAdType = "bannerAd";
  static String rewardAdType = "rewardAd";
  static String interstialAdType = "interstialAd";
}
