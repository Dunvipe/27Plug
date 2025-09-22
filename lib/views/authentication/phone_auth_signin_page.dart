// ignore_for_file: close_sinks, prefer_function_declarations_over_variables, use_build_context_synchronously
import 'dart:async';
import 'dart:ui';

import 'package:challenge/services/twilio_service.dart';
import 'package:challenge/views/authentication/phone_auth_signup_page.dart';
import 'package:challenge/views/authentication/signin_page.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../configurations/app_setup.dart';
import '../../configurations/global_config.dart';
import '../../configurations/parse_config.dart';
import '../../models/UserModel.dart';
import '../../services/social_login_service.dart';
import '../../utilities/helper_classes/cloud_helper.dart';
import '../../utilities/helper_classes/main_helper.dart';
import '../../utilities/main_utilities/colors.dart';
import '../../utilities/main_utilities/shared_manager.dart';
import '../../utilities/main_utilities/size.dart';
import '../../utilities/main_utilities/wooshop_exeption.dart';
import '../../widgets/components_widgets/custom_container.dart';
import '../../widgets/components_widgets/custom_text.dart';
import '../../widgets/components_widgets/form_input_widget.dart';
import '../../widgets/components_widgets/form_simple_text.dart';
import '../../widgets/components_widgets/primary_gradient_button_widget.dart';
import '../../widgets/components_widgets/social_login_button.dart';
import '../../widgets/custom_widgets/terms_and_policy.dart';
import '../../widgets/custom_widgets/text_with_tap.dart';
import '../global/global_loading_page.dart';

class PhoneAuthSignInPage extends StatefulWidget {
  static const String route = '/phone_auth_sign_in';

  final ParseConfigParams? parseConfig;

  const PhoneAuthSignInPage({Key? key, this.parseConfig}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _PhoneAuthSignInPageState createState() => _PhoneAuthSignInPageState();
}

class _PhoneAuthSignInPageState extends State<PhoneAuthSignInPage> {
  get size => MediaQuery.of(context).size;

  final Future<SharedPreferences> prefs = SharedPreferences.getInstance();

  TextEditingController passwordController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();

  StreamController<ErrorAnimationType>? errorController;
  bool hasError = false;

  int _pageIndex = 0;

  ParseFileBase? parseFile;
  late UserModel userData;

  bool isPhoneFormFieldNotEmptyAndValid = false;
  bool isValidationPassword = false;
  String phoneNumber = "";
  String countryCode = "";
  String countryDialCode = "";
  String _pinCode = "";
  PhoneNumber initialNumber = PhoneNumber(isoCode: Config.initialCountry);

  late UserModel user;
  bool isHidden = true;

  @override
  void initState() {
    errorController = StreamController<ErrorAnimationType>();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void showError(int error) {
    MainHelper.hideLoadingDialog(context);

    if (error == WooShopException.connectionFailed) {
      MainHelper.showAppNotificationAdvanced(
          context: context, title: "error".tr(), message: "not_connected".tr());
    } else if (error == WooShopException.accountBlocked) {
      MainHelper.showAppNotificationAdvanced(
          context: context,
          title: "error".tr(),
          message: "auth.account_blocked".tr());
    } else if (error == WooShopException.accountDeleted) {
      MainHelper.showAppNotificationAdvanced(
          context: context,
          title: "error".tr(),
          message: "auth.account_deleted".tr());
    } else {
      MainHelper.showAppNotificationAdvanced(
          isError: true,
          context: context,
          title: "phone_login.login_error_title".tr(),
          message: "phone_login.login_error_explain".tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: _pageIndex,
      children: [
        _phoneNumberFormPage(),
        _pinFormPage(),
        _passwordFormPage(),
      ],
    );
  }

  _moveToPage(int index) {
    setState(() {
      _pageIndex = index;
    });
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
            child: TextWithTap(
              title ?? "",
              fontWeight: FontWeight.w600,
              fontSize: size.height * 0.02,
              color: kContentColorDarkTheme,
            ),
          ),
          backgroundColor: kTransparentColor,
          centerTitle: true,
          leading: Visibility(
            visible: showLeading ?? true,
            child: BackButton(
              onPressed: leadingAction ??
                  () => MainHelper.goBackToPreviousPage(context),
              color: kContentColorDarkTheme,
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
              padding: EdgeInsets.only(
                  left: size.width / 23, right: size.width / 23),
              child: bodyContent!,
            ),
          ],
        ),
      ),
    );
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
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      TextWithTap(
                        "auth.login_into".tr(namedArgs: {
                          "appName": Config.appName,
                        }),
                        color: Colors.white,
                        fontSize: size.height * 0.03,
                        fontWeight: FontWeight.w900,
                      ),
                      const SizedBox(height: 50),
                      //_phoneNumberForm(),
                      _socialLoginButtons(),
                    ],
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TermsAndPolicy(
                      fontSize: screenSize.height * 0.013,
                      padding: const EdgeInsets.only(
                        bottom: 40,
                      ),
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      runSpacing: 0,
                      spacing: 0,
                      children: [
                        TextWithTap(
                          "auth.create_account".tr(),
                          color: Colors.white,
                          fontSize: size.height * 0.015,
                        ),
                        TextWithTap(
                          "auth.signup_".tr(),
                          color: kPrimaryColor,
                          fontSize: size.height * 0.015,
                          fontWeight: FontWeight.w600,
                          onTap: () => MainHelper.goToNavigatorScreen(
                            context,
                            PhoneAuthSignUpPage(parseConfig: widget.parseConfig),
                          ),
                          marginLeft: 10,
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(
                  height: screenSize.height * 0.06,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  _phoneNumberForm() {
    return Visibility(
      visible: widget.parseConfig!.parseConfig != null &&
              widget.parseConfig!.parseConfig.isNotEmpty
          ? widget.parseConfig!.parseConfig[ParseConfigParams.phoneLoginEnabled]
          : true,
      child: Column(
        children: [
          InternationalPhoneNumberInput(
            inputDecoration: InputDecoration(
              hintText: "auth.number_phone".tr(),
              hintStyle:
                  TextStyle(color: kContentColorDarkTheme.withOpacity(0.5)),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                  color: kContentColorDarkTheme,
                ),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                  color: kPrimaryColor,
                ),
              ),
              errorBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                  color: kColorsRed,
                ),
              ),
              focusedErrorBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                  color: kColorsRed,
                ),
              ),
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
            initialValue: initialNumber,
            formatInput: true,
            autoFocus: false,
            autoFocusSearch: true,
            keyboardType: const TextInputType.numberWithOptions(
                signed: false, decimal: false),
          ),
          PrimaryGradientButton(
            context: context,
            buttonText: "continue_".tr(),
            marginVertical: 20,
            padding: const EdgeInsets.all(30),
            backgroundColor: isPhoneFormFieldNotEmptyAndValid
                ? kPrimaryColor
                : kColorsGrey200,
            textColor: isPhoneFormFieldNotEmptyAndValid
                ? kColorsGrey200
                : kPrimaryColor,
            height: size.height * .055,
            onPressed: () {
              if (isPhoneFormFieldNotEmptyAndValid) {
                _checkUser();
              }
            },
          ),
          _loginAlternativeSeparator(),
        ],
      ),
    );
  }

  _loginAlternativeSeparator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        CustomContainer(
          width: size.width * 0.35,
          color: kContentColorDarkTheme.withOpacity(0.5),
        ),
        CustomContainer(
          width: size.width * 0.13,
          child: CustomText(
            'or_'.tr(),
            color: kContentColorDarkTheme.withOpacity(0.5),
            textAlign: TextAlign.center,
          ),
        ),
        CustomContainer(
          width: size.width * 0.35,
          color: kContentColorDarkTheme.withOpacity(0.5),
        ),
      ]),
    );
  }

  void _checkUser() async {
    MainHelper.showLoadingDialog(context);

    QueryBuilder<UserModel> query =
        QueryBuilder<UserModel>(UserModel.forQuery());
    query.whereEqualTo(UserModel.keyPhoneNumberFull, phoneNumber);

    ParseResponse response = await query.query();

    if (response.success && response.results != null) {
      user = response.results?.first as UserModel;
      _sendPhoneVerificationCode();

      MainHelper.hideLoadingDialog(context);
      _moveToPage(1);
    } else {
      MainHelper.hideLoadingDialog(context);
      MainHelper.showAppNotificationAdvanced(
        context: context,
        title: "auth.unknown_phone_title".tr(),
        message: "auth.unknown_phone_message".tr(),
      );
    }
  }

  // ========= Second form page =========
  Widget _pinFormPage() {
    return _formPage(
      leadingAction: () => _emptyPinCodeForm(),
      title: "auth.verify_your_number_".tr(),
      bodyContent: CustomContainer(
        borderWidth: 0,
        height: size.height,
        width: size.width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              height: 10.0,
            ),
            FormSimpleText(
              text: "auth.verification_code_"
                  .tr(namedArgs: {"phoneNumber": phoneNumber}),
              color: kContentColorDarkTheme,
              fontSize: screenSize.height * 0.016,
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 40,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: PinCodeTextField(
                appContext: context,
                length: AppSetup.verificationCodeDigits,
                keyboardType: TextInputType.number,
                obscureText: false,
                animationType: AnimationType.fade,
                autoFocus: true,
                cursorColor: kPrimaryColor,
                cursorHeight: 17,
                textStyle: const TextStyle(
                  color: kContentColorDarkTheme,
                ),
                pinTheme: PinTheme(
                  borderWidth: 0.0,
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(5),
                  fieldHeight: 50,
                  fieldWidth: 40,
                  inactiveColor: kColorsGrey200,
                  inactiveFillColor: kTransparentColor,
                  activeFillColor: kTransparentColor,
                  activeColor: kPrimaryColor,
                  selectedColor: kPrimaryColor,
                  selectedFillColor: Colors.transparent,
                ),
                animationDuration: const Duration(milliseconds: 300),
                backgroundColor: Colors.transparent,
                enableActiveFill: true,
                errorAnimationController: errorController,
                controller: _pinCodeController,
                autovalidateMode: AutovalidateMode.always,
                validator: (value) {
                  return null;
                },
                useHapticFeedback: true,
                hapticFeedbackTypes: HapticFeedbackTypes.selection,
                onCompleted: (code) {
                  MainHelper.showLoadingDialog(context);

                  _pinCode = code;
                  _checkAuthenticationCode();
                },
                beforeTextPaste: (text) {
                  //if you return true then it will show the paste confirmation dialog. Otherwise if false, then nothing will happen.
                  //but you can show anything you want here, like your pop up saying wrong paste format or etc
                  return true;
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FormSimpleText(
                  text: 'auth.resent'.tr(),
                  marginTop: size.width * 0.01,
                  fontSize: size.height * 0.016,
                  color: kPrimaryColor,
                  fontWeight: FontWeight.bold,
                  onTap: () => _sendPhoneVerificationCode(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  _emptyPinCodeForm() {
    setState(() {
      _pinCodeController.text = '';
    });

    _moveToPage(0);
  }

  // ============= Third form page ================
  Widget _passwordFormPage() {
    return _formPage(
      leadingAction: () => _moveToPage(0),
      title: "auth.Password".tr(),
      resizeToAvoidBottomInset: false,
      bodyContent: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 40.0,
                  ),
                  FormSimpleText(
                    text: 'auth.enter_password'.tr(),
                    color: kContentColorDarkTheme,
                    fontSize: size.height * 0.023,
                    fontWeight: FontWeight.bold,
                  ),
                  const SizedBox(
                    height: 20.0,
                  ),
                  Stack(
                    children: [
                      FormInput(
                          hintText: 'auth.password_'.tr(),
                          inputController: passwordController,
                          inputType: TextInputType.text,
                          labelText: 'auth.password_'.tr(),
                          controlLabel: false,
                          obscureText: isHidden,
                          paddingRight: 35,
                          borderColor: kContentColorDarkTheme,
                          onChanged: (value) {
                            String password = passwordController.text;
                            int numCharacter = password.length;

                            if (numCharacter >= 8) {
                              setState(() {
                                isValidationPassword = true;
                              });
                            }
                          }),
                      Positioned(
                        right: 10,
                        top: 20,
                        bottom: 0,
                        child: GestureDetector(
                          onTap: () => _showOrHidePassword(),
                          child: Image.asset(
                            isHidden
                                ? "assets/images/ic_show_password.png"
                                : "assets/images/ic_hide_password.png",
                            width: size.height * 0.023,
                            height: size.height * 0.023,
                            color: kContentColorDarkTheme,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PrimaryGradientButton(
              context: context,
              buttonText: "login_".tr(),
              marginVertical: 20,
              padding: const EdgeInsets.all(30),
              backgroundColor:
                  isValidationPassword ? kPrimaryColor : kColorsBlueGrey200,
              textColor: isValidationPassword ? kColorsGrey200 : kPrimaryColor,
              height: size.height * .055,
              onPressed: () {
                if (isValidationPassword) {
                  MainHelper.showLoadingDialog(context);

                  _login(
                    user.username!,
                    passwordController.text.trim(),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  _showOrHidePassword() {
    setState(() {
      isHidden = !isHidden;
    });
  }

  // ----- Phone number verification methods ------
  _sendPhoneVerificationCode() {
    TwilioService.sendVerificationCode(
      to: phoneNumber,
      objectId: user.objectId!,
      isSignup: false,
    );
  }

  _checkAuthenticationCode() async {
    ParseResponse response = await CloudCodeHelper.verifyCodeSent(
        objectId: user.objectId!, code: _pinCode);

    if (response.success && response.result == true) {
      MainHelper.hideLoadingDialog(context);
      _moveToPage(2);
    } else {
      MainHelper.hideLoadingDialog(context);

      setState(() {
        _pinCodeController.text = "";
      });

      MainHelper.showAppNotificationAdvanced(
        context: context,
        message: "auth.invalid_code".tr(),
      );
    }
  }

  // Sign in user Method
  _login(String username, String password) async {
    MainHelper.showLoadingDialog(context);

    final user = ParseUser(username, password, null);
    var response = await user.login();

    if (response.success) {
      MainHelper.hideLoadingDialog(context);
      UserModel? currentUser = await ParseUser.currentUser();

      // updates current installation's user
      prefs.then((SharedPreferences sharedPreferences) {
        MainHelper.initInstallation(
            currentUser, SharedManager.getDeviceToken(sharedPreferences));
      });

      MainHelper.goToNavigatorScreen(
          context,
          GlobalLoadingPage(
            currentUser: currentUser,
          ),
          back: false,
          finish: true);
    } else {
      showError(response.error!.code);
    }
  }

  // ====================== Social Logins ==========================
  Widget _socialLoginButtons() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SocialLoginButton(
          buttonText: 'auth.email_username'.tr(),
          pngButtonIcon: "assets/images/ic_tab_profile.png",
          onTap: () => MainHelper.goToNavigatorScreen(
            context,
            const SignInPage(),
          ),
          iconColor: kContentColorDarkTheme,
        ),
        Visibility(
          visible: MainHelper.isIOSPlatform() &&
                  widget.parseConfig!.parseConfig != null &&
                  widget.parseConfig!.parseConfig.isNotEmpty
              ? widget
                  .parseConfig!.parseConfig[ParseConfigParams.appleLoginEnabled]
              : MainHelper.isIOSPlatform()
                  ? true
                  : false,
          child: SocialLoginButton(
            buttonText: 'auth.apple_login'.tr(),
            pngButtonIcon: "assets/images/apple-logo.png",
            onTap: () => SocialLogin.loginApple(context),
            iconColor: kColorsGrey,
          ),
        ),
        Visibility(
          visible: widget.parseConfig!.parseConfig != null &&
                  widget.parseConfig!.parseConfig.isNotEmpty
              ? widget.parseConfig!
                  .parseConfig[ParseConfigParams.googleLoginEnabled]
              : true,
          child: SocialLoginButton(
            buttonText: 'auth.google_login'.tr(),
            pngButtonIcon: "assets/images/google-logo.png",
            onTap: () => SocialLogin.googleLogin(context),
          ),
        ),
      ],
    );
  }
}
