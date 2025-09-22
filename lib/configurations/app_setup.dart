import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:easy_localization/easy_localization.dart';

import 'app_info.dart';

class AppSetup {

  static const bool isDebug = kDebugMode;

  static String appName = AppInfo.appName;
  static String appPackageName = AppInfo.packageName;
  static String appVersion = AppInfo.appVersion;
  static const String dataBaseName = '/Challenge';
  static String bio = "welcome_bio".tr(namedArgs: {"app_name" : appName});
  static final List<String> allowedCountries = ['LB','AO']; //['FR', 'CA', 'US', 'AO', 'BR'];
  static final List<String> allowedCountriesName = ['Lebanon']; //['FR', 'CA', 'US', 'AO', 'BR'];
  static const int verificationCodeDigits = 6;
  
  // User fields
  static const int userSignupCredit = 10;
  static const int minimumAgeToRegister = 16;
  
  //Images configurations
  static const bool useWatermarkInPhotos = false;
  
  //Withdraw calculations
  static const int pointsEarnPercent = 70; //Percent to give the streamer.
  static const int withDrawPercent = 70; //Percent to give the streamer.
  static const int agencyPercent = 10; //Percent to give the agency.
  static const int pointsNeededToRedeem = 7000; // Minimum points needed to redeem

  static const String agencySupportNumber = "";
  static const String coinsSupportNumber = "+244915452765";
  static const String customerSupportNumber = "";

  //Lives
  static const int maxSecondsToShowBigGift = 5; //In seconds

}