import 'package:flutter/foundation.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';

// A class for parse server config params - using Singleton design pattern
class ParseConfigParams {
  static const String agoraAppId = 'agora_app_id';
  static const String googleAdmob = 'googleAdsEnabled';
  static const String sendGridEmail = 'sendGridEmail';
  static const String senderGridApiKey = 'senderGridApiKey';
  static const String privacyPolicyUrl = 'privacyPolicyUrl';
  static const String termsOfUseUrl = 'termsOfUseUrl';
  static const String supportUrl = 'supportUrl';
  static const String twilioPhoneNumber = 'twilioPhoneNumber';
  static const String twilioAccountSid = 'twilioAccountSid';
  static const String twilioAuthToken = 'twilioAuthToken';
  static const String oneSignalAppId = 'oneSignalAppId';

  static const String googleLoginEnabled = 'googleLoginEnabled';
  static const String phoneLoginEnabled = 'phoneLoginEnabled';
  static const String appleLoginEnabled = 'appleLoginEnabled';

  // Parameter for the single instance
  static ParseConfigParams? _instance;

  // Parameter for all return configuration of the single class instance
  dynamic parseConfig = [];

  // ==== Class constructor (it's run only once) ====
  ParseConfigParams._internal() {
    _getConfigParams();
  }

  factory ParseConfigParams() {
    _instance ??= ParseConfigParams._internal();
    return _instance!;
  }

  _getConfigParams() async {
    ParseResponse response = await ParseConfig().getConfigs();
    parseConfig = response.result;

    if (kDebugMode) {
      // print("Server config params: $parseConfig");
    }
  }
}
