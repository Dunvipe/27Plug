import 'dart:ui';

class Config {
  //FireBase Setup
  static const String packageNameAndroid = "com.johnkiigi.plug";
  static const String appBundleID = "com.johnkiigi.plug";
  static const String iosAppStoreId = "1614015236";
  static const String packageName = "com.johnkiigi.plug";
  static const String appName = "27plug";
  static const String appVersion = "1.0.0";
  static const String companyName = "";
  static const String appOrCompanyUrl = "";
  static const String initialCountry = 'KE'; // Kenya

  // Video time duration
  static const String videoLimitTimeDuration = "00:30";
  static const String videoDefaultTimeDuration = "00:00";
  static const int videoMaxDuration = 30;

  // Android Admob ad
  static const String admobAndroidRewardedVideoAd =
      "ca-app-pub-1662459820848974/1296241583";
  static const String admobAndroidBannerAd =
      "ca-app-pub-1662459820848974/4097664744";
  static const String admobAndroidOpenUp =
      "ca-app-pub-1662459820848974/6756166417";
  static const String admobAndroidNativeAd =
      "ca-app-pub-1662459820848974/2450089897";

  // iOS Admob ad
  static const String admobIOSRewardedVideoAd =
      "ca-app-pub-1662459820848974/8065105899";
  static const String admobIOSBannerAd =
      "ca-app-pub-1662459820848974/6903356057";
  static const String admobIOSOpenUp = "ca-app-pub-1662459820848974/1842601063";
  static const String admobAIOSNativeAd = "";

  // Production Parse Server Installation
  /*static const String serverUrl = "https://parseapi.back4app.com/";
  static const String liveQueryUrl = "wss://27plug.b4a.io/";
  static const String appId = "ztDjVufj0WhHhcCpnfr9yvJKOJT91SqYGVRLCtip";
  static const String clientKey = "n1uCWUzVtHhVCnxo6pJ4EOwBaLs9AUvtNOUujh53";
  static const String masterKey = "QIYwS6Vyg5RzjORgWDrKHP6zgZSrU4IImsatuEdi";*/

  // Development parse server Installation
  static const String serverUrl = "https://parseapi.back4app.com/";
  static const String liveQueryUrl = "wss://27plugdevelopment.b4a.io/";
  static const String appId = "55H52NyLX9aJrhKpqgumJSbNxYq6r1P4xMI2vc76";
  static const String clientKey = "iZF5loXkJ0mltQWQbA6XQrFrct7tbTJ4BPSvm7io";
  static const String masterKey = "k11I2ylRBOTEviPtdlxABhradFraiIHUwunKujjy";

  //More Services Setup
  static const String pushGcm = "422802060202";
  static const String webPushCertificate =
      "BGI8pjqCuBXerU2UW6nxJ_cpn2nikt_Ur5qxERyPyk0FACdhdmjbcfyJsUiofSkSB9U8n_tjZEjE1ePOy2zz_DI";

  static const String googleApiKeyGeo =
      "AIzaSyBEk8SqQQvknd2bYwyqoUsmc5hTLkVPmK4"; // Change
  static const String googleIosApiKeyGeo =
      "AIzaSyCJDCWH0H42H-AzBGQmyK_VU4Z7aPVBKbw";
  static const String googleAndroidApiKeyGeo =
      "AIzaSyA5t-uD0UNgHTB2sSVkOua3Vk40UUwP2Z0";
  static const String googleWebApiKeyGeo =
      "AIzaSyAeh8HZBZEBwFoCG9BYcJRuumLweTmTBaY";

  //Languages Setup
  static String defaultLanguage = "en"; // English is default language.
  static List<Locale> languages = [
    Locale(defaultLanguage), //Locale('pt'),
    //Locale('fr')
  ];

  // Dynamic link
  static const String videoSuffix = "video";
  static const String inviteSuffix = "invite";
  static const String uriPrefix = "https://27plug.page.link";
  static const String link = "https://27plug.page.link";

  // Web links for help, privacy policy and terms of use. Setup
  static const String helpCenterUrl = "";
  static const String privacyPolicyUrl = "";
  static const String termsOfUseUrl = "";

  //Google Play and Apple Pay In-app Purchases IDs Setup
  static const String credit100 = "27plug.100.credits";
  static const String credit200 = "27plug.200.credits";
  static const String credit300 = "27plug.300.credits";
  static const String credit500 = "27plug.500.credits";
  static const String credit1000 = "27plug.1000.credits";
  static const String credit2200 = "27plug.2200.credits";
  static const String credit5260 = "27plug.5260.credits";
  static const String credit10600 = "27plug.10600.credits";

  // Signup reward credits
  static const int signupGoldenCoinCredit = 5;
  static const int completeSignupGoldenCoinCredit = 100;

  // Selection rewards
  static const int userSelectionReward = 1;
  static const int challengerSelectionReward = 1;

  // Live points
  static const int userLivePoints = 10;
  static const int endLivePoints = 1;

  // Progress Bar Percentage Limit
  static const int progressBarLimit = 2000000;

  // Admob
  static const int rewardedCredit = 1;

  // Multi camera live steam
  int maxMultiCameraLiveStreamLimit = 5;

  // optOut ads delay
  static int oupOutTimeDelay = 5;

  // Vendor user email
  static String vendorUserEmail = "";

  // Encryption and decryption (for phone number login)
  static const String encryptionKey = 'g1gjg1j2gj12g3g23hjg3hg23jh3jumk';
}
