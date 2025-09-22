import 'dart:ui';

import 'package:challenge/views/authentication/phone_auth_signin_page.dart';
import 'package:challenge/views/authentication/signin_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../configurations/parse_config.dart';
import '../../models/UserModel.dart';
import '../../services/social_login_service.dart';
import '../../utilities/helper_classes/main_helper.dart';
import '../../utilities/main_utilities/colors.dart';
import '../../utilities/main_utilities/size.dart';
import '../../widgets/components_widgets/custom_container.dart';
import '../../widgets/components_widgets/custom_text.dart';
import '../../widgets/components_widgets/form_simple_text.dart';
import '../../widgets/components_widgets/primary_gradient_button_widget.dart';

class LoginPage extends StatefulWidget {
  static String route = "/login";

  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  ParseConfigParams parseConfig = ParseConfigParams();

  var size = screenSize;
  final Future<SharedPreferences> prefs = SharedPreferences.getInstance();

  TextEditingController passwordController = TextEditingController();
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController aboutYouTitleEditingController =
  TextEditingController();

  TextEditingController birthdayEditingController = TextEditingController();
  TextEditingController nicknameEditingController = TextEditingController();

  TextEditingController emailController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();

  TextEditingController firstNameEditingController = TextEditingController();
  TextEditingController lastNameEditingController = TextEditingController();

  TextEditingController mainAddressEditingController = TextEditingController();
  TextEditingController complementAddressEditingController =
  TextEditingController();
  TextEditingController countryAddressEditingController =
  TextEditingController();

  final TextEditingController formPhoneNumberController =
  TextEditingController();

  int currentPage = 0;

  bool isPhoneFormFieldNotEmptyAndValid = false;
  bool isValidationPassword = false;
  String phoneNumber = "";
  String countryCode = "";
  String countryDialCode = "";
  final String _pinCode = "";

  _moveToPage(int index){
    setState(() {
      currentPage = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: currentPage,
      children: const [

      ],
    );
  }

  Widget _formPage(
      {Function()? leadingAction,
        Widget? bodyContent,
        bool? resizeToAvoidBottomInset,
        String? title,
        bool? showLeading}) {
    return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          backgroundColor: kTransparentColor,
          resizeToAvoidBottomInset: resizeToAvoidBottomInset ?? false,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: Visibility(
              visible: title != null,
              child: Text(
                title ?? "",
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: size.width / 25),
              ),
            ),
            backgroundColor: kTransparentColor,
            centerTitle: true,
            leading: Visibility(
              visible: showLeading ?? true,
              child: BackButton(
                onPressed: leadingAction ??
                        () => MainHelper.goBackToPreviousPage(context),
                color: MainHelper.getColorStandard(),
              ),
            ),
          ),
          body: Stack(
            children: [
              CustomContainer(
                borderWidth: 0,
                color: kTransparentColor,
                width: size.width,
                height: size.height,
                imageDecoration: "assets/images/app_bg.png",
              ),
              ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                  child: CustomContainer(
                    width: size.width,
                    height: size.height,
                  ),
                ),
              ),
              Padding(
                padding:
                EdgeInsets.only(left: size.width / 23, right: size.width / 23),
                child: SafeArea(child: bodyContent!),
              ),
            ],
          ),
        ));
  }

  // ========= First form page ==========
  Widget _phoneNumberFormPage() {
    return _formPage(
      showLeading: false,
      bodyContent: CustomContainer(
        borderWidth: 0,
        height: size.height,
        width: size.width,
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                InternationalPhoneNumberInput(
                  /*initialValue: PhoneNumber(
                    dialCode: AppInfo.initialDialCode,
                    isoCode: AppInfo.initialIsoCode,
                  ),*/
                  inputDecoration: InputDecoration(
                    hintText: "auth.number_phone".tr(),
                    hintStyle: const TextStyle(color: kContentColorDarkTheme),
                  ),
                  errorMessage: "auth.invalid_phone_number".tr(),
                  searchBoxDecoration: InputDecoration(
                    hintText: "auth.country_input_hint".tr(),
                  ),
                  onInputChanged: (PhoneNumber number) {
                    phoneNumber = number.phoneNumber!;
                    countryCode = number.isoCode!;
                    countryDialCode = number.dialCode!;
                  },
                  onInputValidated: (bool valid) {
                    setState(() {
                      isPhoneFormFieldNotEmptyAndValid = valid;
                    });
                  },
                  countrySelectorScrollControlled: true,
                  selectorConfig: SelectorConfig(
                      selectorType: PhoneInputSelectorType.DIALOG,
                      showFlags: true,
                      useEmoji: MainHelper.isWebPlatform() ? false : true,
                      setSelectorButtonAsPrefixIcon: true,
                      trailingSpace: true,
                      leadingPadding: 5),
                  ignoreBlank: false,
                  spaceBetweenSelectorAndTextField: 10,
                  autoValidateMode: AutovalidateMode.onUserInteraction,
                  textStyle: const TextStyle(
                    color: kContentColorDarkTheme,
                  ),
                  selectorTextStyle: const TextStyle(
                      color: kContentColorDarkTheme,
                      fontSize: 16,
                      fontWeight: FontWeight.normal),
                  // countries: AppSetup.allowedCountries,
                  textFieldController: phoneNumberController,
                  formatInput: true,
                  autoFocus: false,
                  autoFocusSearch: true,
                  keyboardType: const TextInputType.numberWithOptions(
                      signed: false, decimal: false),
                  inputBorder: const OutlineInputBorder(
                    borderSide: BorderSide(
                      color: kContentColorDarkTheme,
                    ),
                  ),
                ),
                PrimaryGradientButton(
                  context: context,
                  buttonText: "login_signup".tr(),
                  // borderRadius: size.width / 15,
                  marginVertical: 20,
                  padding: const EdgeInsets.all(30),
                  backgroundColor: isPhoneFormFieldNotEmptyAndValid
                      ? kPrimaryColor
                      : kColorsGrey200,
                  textColor: isPhoneFormFieldNotEmptyAndValid
                      ? kColorsGrey200
                      : kPrimaryColor,
                  height: size.width / 7,
                  width: size.width / .7,
                  onPressed: () {
                    if (isPhoneFormFieldNotEmptyAndValid) {
                      _ckeckedUser();
                    } else {
                      MainHelper.showAppNotificationAdvanced(
                        context: context,
                        title: 'auth.invalid_number'.tr(),
                        message: 'auth.invalid_number_message'.tr(),
                      );
                    }
                  },
                ),
                _loginAlternativeSeparator(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  _loginAlternativeSeparator(){
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomContainer(
              width: size.width * 0.35,
              color: kContentColorDarkTheme,
            ),
            CustomContainer(
              width: size.width * 0.13,
              child: CustomText(
                'or_'.tr(),
                color: kContentColorDarkTheme,
                textAlign: TextAlign.center,
              ),
            ),
            CustomContainer(
              width: size.width * 0.35,
              color: kContentColorDarkTheme,
            ),
          ]
      ),
    );
  }

  void _ckeckedUser() async {
    QueryBuilder<UserModel> query =
    QueryBuilder<UserModel>(UserModel.forQuery());
    query.whereEqualTo(
        UserModel.keyPhoneNumber, phoneNumberController.text.trim());
    query.whereEqualTo(UserModel.keyCountryCode, countryCode);

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {

      _moveToPage(2);
    } else {
      _sendPhoneVerificationCode();
    }
  }



  _socialLoginButton({
    required String buttonText,
    required VoidCallback onTap,
    String? pngButtonIcon,
  }) {
    return CustomContainer(
      onTap: onTap,
      width: size.width * 0.77,
      height: size.width / 9,
      marginTop: 20,
      color: false ? kContentColorLightTheme : kContentColorDarkTheme,
      borderRadius: 20,
      borderColor:
          false ? kTransparentColor : kContentColorLightTheme.withOpacity(0.4),
      child: Stack(
        children: [
          if (pngButtonIcon != null)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 20.0, right: 15),
                  child: Image.asset(
                    pngButtonIcon,
                    width: size.width * 0.06,
                    height: size.width * 0.06,
                  ),
                ),
              ],
            ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: CustomText(
                  buttonText,
                  color: kContentColorLightTheme,
                  fontSize: 14,
                  marginLeft: 10,
                  fontWeight: FontWeight.bold,
                  marginTop: 3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget body() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [

        Padding(
          padding: const EdgeInsets.only(),
          child: FormSimpleText(
            text: "Login",
            fontSize: size.width / 20,
            color: kContentColorLightTheme,
          ),
        ),
        Visibility(
          visible: MainHelper.isIOSPlatform()
              && parseConfig.parseConfig != null
              && parseConfig.parseConfig.isNotEmpty
              ? parseConfig.parseConfig[ParseConfigParams.appleLoginEnabled]
              : MainHelper.isIOSPlatform() ? true : false,
          child: _socialLoginButton(
            buttonText: 'Apple',
            pngButtonIcon: "assets/images/apple-logo.png",
            onTap: () => SocialLogin.loginApple(context),
          ),
        ),
        Visibility(
          visible: parseConfig.parseConfig != null
              && parseConfig.parseConfig.isNotEmpty
              ? parseConfig.parseConfig[ParseConfigParams.googleLoginEnabled]
              : true,
          child: _socialLoginButton(
            buttonText: 'Google',
            pngButtonIcon: "assets/images/google-logo.png",
            onTap: () => SocialLogin.googleLogin(context),
          ),
        ),
        Visibility(
          visible: parseConfig.parseConfig != null
              && parseConfig.parseConfig.isNotEmpty
              ? parseConfig.parseConfig[ParseConfigParams.phoneLoginEnabled]
              : true,
          child: _socialLoginButton(
              buttonText: 'Phone',
              pngButtonIcon: "assets/images/phone-login-logo.png",
              onTap: () => MainHelper.goToNavigatorScreen(
                   context, const PhoneAuthSignInPage(),
                  ),
          ),
        ),
        _socialLoginButton(
          buttonText: 'Email or username',
          pngButtonIcon: "assets/images/ic_tab_profile.png",
          onTap: () => MainHelper.goToNavigatorScreen(
            context, const SignInPage(),
          ),
        ),
        const SizedBox(
          height: 10.0,
        ),
      ],
    );
  }


  _sendPhoneVerificationCode(){

  }
}
