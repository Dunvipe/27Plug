import 'package:challenge/utilities/helper_classes/cloud_helper.dart';
import 'package:easy_localization/easy_localization.dart';

import '../configurations/global_setup.dart';
import '../configurations/parse_config.dart';

class TwilioService {
  static ParseConfigParams parseConfigInstance = ParseConfigParams();

  static sendVerificationCode({
    required String to,
    required String objectId,
    required bool isSignup,
  }){

    return CloudCodeHelper.sendCodeToPhoneNumber(
      objectId: objectId,
      isSignup: isSignup,
      message: "auth.verification_code_message".tr(namedArgs: {
        "appName":Setup.appName,
      }),
      to: to,
      from: parseConfigInstance.parseConfig[ParseConfigParams.twilioPhoneNumber],
      accountSid: parseConfigInstance.parseConfig[ParseConfigParams.twilioAccountSid],
      authToken: parseConfigInstance.parseConfig[ParseConfigParams.twilioAuthToken],
    );

  }

}