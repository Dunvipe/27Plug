// ignore_for_file: deprecated_member_use, library_private_types_in_public_api, use_build_context_synchronously
import 'dart:async';
import 'dart:ui';

import 'package:challenge/utilities/helper_classes/main_helper.dart';
import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:challenge/views/authentication/signin_page.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../configurations/app_setup.dart';
import '../../configurations/global_config.dart';
import '../../configurations/global_setup.dart';
import '../../configurations/parse_config.dart';
import '../../models/UserModel.dart';
import '../../utilities/helper_classes/cloud_helper.dart';
import '../../utilities/main_utilities/size.dart';
import '../../widgets/components_widgets/custom_container.dart';
import '../../widgets/components_widgets/form_input_widget.dart';
import '../../widgets/components_widgets/form_simple_text.dart';
import '../../widgets/components_widgets/primary_gradient_button_widget.dart';
import '../../widgets/custom_widgets/container_with_corner.dart';
import '../../widgets/custom_widgets/text_with_tap.dart';

class ForgotPasswordPage extends StatefulWidget {
  static const String route = '/forgot';

  const ForgotPasswordPage({Key? key}) : super(key: key);

  @override
  _ForgotPasswordPageState createState() => _ForgotPasswordPageState();
} 

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  get size => MediaQuery.of(context).size;
  final TextEditingController _emailEditingController = TextEditingController();
  final TextEditingController _passwordEditingController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  StreamController<ErrorAnimationType>? errorController;
  bool hasError = false;

  int _pageIndex = 0;

  String _pinCode = "";
  bool _resend = false;
  UserModel? _user;

  bool hidePassword = true;
  bool isEmailFieldFilled = false;
  bool isValidationPassword = false;

  ParseConfigParams parseConfig = ParseConfigParams();

  _togglePasswordVisibility(){
    setState(() {
      hidePassword = !hidePassword;
    });
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _emailEditingController.dispose();
    _passwordEditingController.dispose();
    _pinCodeController.dispose();
    super.dispose();
  }

  _validateEmail(String value){
    /*if(value.trim().isEmpty){
      MainHelper.showAppNotificationAdvanced(
        context: context,
        message: "auth.no_email_account".tr(),
        title: "error".tr(),
      );
    } else */

    if(!MainHelper.isValidEmail(value.trim())){
      MainHelper.showAppNotificationAdvanced(
        context: context,
        message: "auth.invalid_email".tr(),
        // title: "error".tr(),
      );
    } else {
      _sendCodeToEmail(value.trim());
    }

  }

  _showMessage(String title, String message, bool isError){
    MainHelper.showAppNotificationAdvanced(
        title: title,
        message: message,
        isError: isError,
        context: context
    );
  }

  _checkEmailForm(){
    if(_emailEditingController.text.trim().isNotEmpty){
      setState(() { isEmailFieldFilled = true; });
    } else {
      setState(() { isEmailFieldFilled = false; });
    }
  }

  Future<void> showSuccess() async {
    MainHelper.hideLoadingDialog(context);

    MainHelper.showAppNotificationAdvanced(context: context,
        title: "auth.forgot_sent".tr(),
        message: "auth.email_explain".tr(), isError: false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: IndexedStack(
          index: _pageIndex,
          children: [
            _emailForm(),
            _pinCodeFormPage(),
            _passwordForm(),
          ],
        ),
    );
  }

  Widget _formPage(
      {Function()? leadingAction,
        Widget? content,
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
              fontSize: screenSize.height * 0.02,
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
              width: screenSize.width,
              height: screenSize.height,
              imageDecoration: "assets/images/app_bg.png",
            ),
            ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                child: CustomContainer(
                  width: screenSize.width,
                  height: screenSize.height,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                left: screenSize.width / 23,
                right: screenSize.width / 23),
              child: content,
            ),
          ],
        ),
      ),
    );
  }

  _moveToPage(int index){
    setState(() {
      _pageIndex = index;
    });
  }

  Widget formPage({Widget? body}){
    return Scaffold(
      backgroundColor:
      MainHelper.isDarkMode(context) ? kWelcomeDarkMode : Colors.white,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          ContainerCorner(
            borderWidth: 0,
            color: kTransparentColor,
            width: size.width,
            height: size.height,
            imageDecoration: "assets/images/app_bg.png",
          ),
          ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: ContainerCorner(
                width: size.width,
                height: size.height,
              ),
            ),
          ),
          ContainerCorner(
            height: size.height,
            width: size.width,
            child:body!,
          ),
        ],
      ),
    );
  }

  // -- Email form ----
  Widget emailForm(){
    return formPage(
      body: Stack(
        children: [
          ContainerCorner(
            borderWidth: 0,
            height: size.height,
            width: size.width,
            color: Colors.black.withOpacity(0.4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextWithTap(
                  "forgot_password".tr().toUpperCase(),
                  color: Colors.white,
                  fontSize: size.height * 0.03,
                  fontWeight: FontWeight.w900,
                ),
                ContainerCorner(
                  radiusBottomRight: 20,
                  borderWidth: 2,
                  imageDecoration: "assets/images/btn_design.png",
                  radiusTopLeft: 20,
                  marginTop: size.width / 15,
                  height: size.height * 0.05,
                  marginLeft: size.width / 8,
                  marginRight: size.width / 8,
                  width: size.width,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Center(
                      child: TextField(
                        autocorrect: false,
                        keyboardType: TextInputType.emailAddress,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        controller: _emailEditingController,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: size.height * 0.02,
                        ),
                        decoration: InputDecoration(
                          hintText: "email_".tr().toLowerCase(),
                          hintStyle: GoogleFonts.azeretMono(
                              color: Colors.white,
                              fontSize: size.height * 0.02),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                ),
                ContainerCorner(
                  radiusBottomRight: 20,
                  borderWidth: 2,
                  imageDecoration: "assets/images/white_btn.png",
                  radiusTopLeft: 20,
                  marginTop: size.width / 20,
                  height: size.height * 0.05,
                  marginLeft: size.width / 10,
                  marginRight: size.width / 10,
                  width: size.width,
                  onTap: () {
                    _validateEmail(_emailEditingController.text.trim());
                  },
                  child: Center(
                    child: TextWithTap(
                      "send_code".tr().toUpperCase(),
                      color: kPrimaryColor,
                      fontWeight: FontWeight.w900,
                      fontSize: size.height * 0.02,
                    ),
                  ),
                ),
                TextWithTap(
                  "auth.return_login".tr().toUpperCase(),
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  marginTop: size.width / 20,
                  fontSize: size.height * 0.017,
                  onTap: () => MainHelper.goToNavigatorScreen(
                      context, const SignInPage()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emailForm(){
    return _formPage(
      title: "forgot_password".tr(),
      content: Stack(
        children: [
          ContainerCorner(
            borderWidth: 0,
            height: size.height,
            width: size.width,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FormSimpleText(
                  text: "auth.forgot_password_message".tr(),
                  color: kContentColorDarkTheme,
                  fontSize: screenSize.height * 0.016,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20,),
                FormInput(
                    hintText: "email_".tr(),
                    inputController: _emailEditingController,
                    inputType: TextInputType.emailAddress,
                    labelText: "email_".tr(),
                    controlLabel: false,
                    paddingRight: 35,
                    borderColor: kContentColorDarkTheme,
                    onChanged: (value) => _checkEmailForm(),
                ),
                PrimaryGradientButton(
                  context: context,
                  buttonText: "send_code".tr(),
                  marginVertical: 20,
                  padding: const EdgeInsets.all(30),
                  backgroundColor: isEmailFieldFilled
                      ? kPrimaryColor
                      : kColorsGrey200,
                  textColor: isEmailFieldFilled
                      ? kColorsGrey200
                      : kPrimaryColor,
                  height: size.height * .055,
                  onPressed: () {
                    if (isEmailFieldFilled) {
                      _validateEmail(_emailEditingController.text.trim());
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------ Phone validate code form page ----------
  Widget pinCodeFormPage() {
    return formPage(
      body:  Stack(
        children: [
          ContainerCorner(
            borderWidth: 0,
            height: size.height,
            width: size.width,
            color: Colors.black.withOpacity(0.4),
            child:Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TextWithTap(
                  "verify_code".tr().toUpperCase(),
                  color: Colors.white,
                  fontSize: size.height * 0.03,
                  fontWeight: FontWeight.w900,
                  marginBottom: size.height * 0.05,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal:size.width * 0.1),
                  child: PinCodeTextField(
                    appContext: context,
                    length: Setup.verificationCodeDigits,
                    keyboardType: TextInputType.number,
                    obscureText: false,
                    animationType: AnimationType.fade,
                    autoFocus: false,
                    cursorColor: kPrimaryColor,
                    cursorHeight: 17,
                    textStyle: const TextStyle(
                      color: kPrimaryColor,
                    ),
                    pinTheme: PinTheme(
                      borderWidth: 2.0,
                      shape: PinCodeFieldShape.underline,
                      borderRadius: BorderRadius.zero,
                      fieldHeight: 40,
                      fieldWidth: 45,
                      activeFillColor: Colors.transparent,
                      inactiveFillColor: Colors.transparent,
                      selectedFillColor: Colors.transparent,
                      activeColor: kPrimaryColor,
                      inactiveColor: Colors.white,
                      selectedColor: kPrimaryColor,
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
                    onChanged: (value) {
                      setState(() {
                        if (value.length == Setup.verificationCodeDigits) {
                          //_isCodeEntered = true;
                        } else {
                          //_isCodeEntered = false;
                        }
                      });
                    },
                    onCompleted: (v) {
                      MainHelper.showLoadingDialog(context);
                      _pinCode = v;
                      _verifyCodeFromEmail(_pinCode);
                    },
                    beforeTextPaste: (text) {
                      //if you return true then it will show the paste confirmation dialog. Otherwise if false, then nothing will happen.
                      //but you can show anything you want here, like your pop up saying wrong paste format or etc
                      return true;
                    },
                  ),
                ),
                TextWithTap(
                  'resent_code'.tr().toUpperCase(),
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  marginTop: size.width / 15,
                  fontSize: size.height * 0.017,
                  onTap: () {
                    // resend code method is called here
                    _sendCodeToEmail(_emailEditingController.text.trim());
                    _resend = true;
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pinCodeFormPage() {
    return _formPage(
      leadingAction: () => _emptyPinCodeForm(),
      title: "verify_code".tr(),
      content: CustomContainer(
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
                  .tr(namedArgs: {"phoneNumber": _emailEditingController.text}),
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
                  _verifyCodeFromEmail(_pinCode);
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
                  onTap: () {
                    // resend code method is called here
                    _sendCodeToEmail(_emailEditingController.text.trim());
                    _resend = true;
                  },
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

  // -- Password form ----
  Widget passwordForm(){
    return formPage(
      body: Stack(
        children: [
          ContainerCorner(
            borderWidth: 0,
            height: size.height,
            width: size.width,
            color: Colors.black.withOpacity(0.4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextWithTap(
                  "reset_password".tr().toUpperCase(),
                  color: Colors.white,
                  fontSize: size.height * 0.03,
                  fontWeight: FontWeight.w900,
                ),
                TextWithTap(
                  "auth.password_length".tr(),
                  color: Colors.white,
                  fontSize: size.height * 0.015,
                  fontWeight: FontWeight.w900,
                  marginTop: size.height * 0.03,
                  textAlign: TextAlign.center,
                  marginRight: 20,
                  marginLeft: 20,
                ),
                ContainerCorner(
                  radiusBottomRight: 20,
                  borderWidth: 2,
                  imageDecoration: "assets/images/btn_design.png",
                  radiusTopLeft: 20,
                  marginTop: size.width / 15,
                  height: size.height * 0.05,
                  marginLeft: size.width / 8,
                  marginRight: size.width / 8,
                  width: size.width,
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 35, right: 35),
                        child: Center(
                          child: TextField(
                            autocorrect: false,
                            keyboardType: TextInputType.text,
                            obscureText: hidePassword,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            controller: _passwordEditingController,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: size.height * 0.02,
                            ),
                            decoration: InputDecoration(
                              hintText: "new_password".tr().toLowerCase(),
                              hintStyle: GoogleFonts.azeretMono(
                                  color: Colors.white,
                                  fontSize: size.height * 0.02),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: size.height * 0.013,
                        child: GestureDetector(
                          onTap: () => _togglePasswordVisibility(),
                          child: Image.asset(
                            hidePassword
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
                ),
                ContainerCorner(
                  radiusBottomRight: 20,
                  borderWidth: 2,
                  imageDecoration: "assets/images/white_btn.png",
                  radiusTopLeft: 20,
                  marginTop: size.width / 20,
                  height: size.height * 0.05,
                  marginLeft: size.width / 10,
                  marginRight: size.width / 10,
                  width: size.width,
                  onTap: () {
                    if(_passwordEditingController.text.trim().isEmpty){
                      _showMessage(
                        "auth.required_password_title".tr(),
                        "auth.required_password_message".tr(),
                        true,
                      );
                    } else {
                      _checkPasswordLength();
                    }
                  },
                  child: Center(
                    child: TextWithTap(
                      "reset.reset_password".tr().toUpperCase(),
                      color: kPrimaryColor,
                      fontWeight: FontWeight.w900,
                      fontSize: size.height * 0.02,
                    ),
                  ),
                ),
                TextWithTap(
                  "auth.return_login".tr().toUpperCase(),
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  marginTop: size.width / 10,
                  fontSize: size.height * 0.017,
                  onTap: () => MainHelper.goToNavigatorScreen(
                      context, const SignInPage()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _passwordForm() {
    return _formPage(
      leadingAction: () => _moveToPage(0),
      title: "reset_password".tr(),
      resizeToAvoidBottomInset: false,
      content: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(height: 40.0,),
                  FormSimpleText(
                    text: 'auth.create_password'.tr(),
                    color: kContentColorDarkTheme,
                    fontSize: size.height * 0.023,
                    fontWeight: FontWeight.bold,
                  ),
                  const SizedBox(height: 20.0,),
                  Stack(
                    children: [
                      FormInput(
                          hintText: "new_password".tr(),
                          inputController: _passwordEditingController,
                          inputType: TextInputType.text,
                          labelText: "new_password".tr(),
                          controlLabel: false,
                          obscureText: hidePassword,
                          paddingRight: 35,
                          borderColor: kContentColorDarkTheme,
                          onChanged: (value) {
                            String password = _passwordEditingController.text;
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
                          onTap: () => _togglePasswordVisibility(),
                          child: Image.asset(
                            hidePassword
                                ? "assets/images/ic_show_password.png"
                                : "assets/images/ic_hide_password.png",
                            width: size.height * 0.023,
                            height: size.height * 0.023,
                            color: kContentColorDarkTheme,
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
            PrimaryGradientButton(
              context: context,
              buttonText: "reset.reset_password".tr(),
              marginVertical: 20,
              padding: const EdgeInsets.all(30),
              backgroundColor:
              isValidationPassword ? kPrimaryColor : kColorsBlueGrey200,
              textColor: isValidationPassword ? kColorsGrey200 : kPrimaryColor,
              height: size.height * .055,
              onPressed: () {
                if (isValidationPassword) {
                  _resetPassword();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ----------- Email verification method ------------------------
  Future<void> _sendCodeToEmail(String emailAddress) async {
    MainHelper.showLoadingDialog(context);

    QueryBuilder<UserModel> query =
    QueryBuilder<UserModel>(UserModel.forQuery());
    query.whereEqualTo(UserModel.keyEmail, emailAddress);

    ParseResponse response = await query.query();

    if (response.success && response.results == null) {
      MainHelper.hideLoadingDialog(context);
      _showMessage('reset.unknown_email_title'.tr(),
          'reset.unknown_email_message'.tr(), true);
    } else {
      _user = response.results!.first as UserModel;
      ParseResponse parseResponse;

      parseResponse = await CloudCodeHelper.sendCodeToEmail(
          user: _user!,
          from: parseConfig.parseConfig[ParseConfigParams.sendGridEmail],
          to: _emailEditingController.text.trim(),
          apiKey: parseConfig.parseConfig[ParseConfigParams.senderGridApiKey],
      );

      if(parseResponse.success){
        MainHelper.hideLoadingDialog(context);

        if(parseResponse.result != null && parseResponse.result){
          // After the code is sent execute the lines bellow
          MainHelper.removeFocusOnTextField(context);
          _pinCodeController.text = "";

          if(!_resend){
            _moveToPage(1);
          }else{
            _resend = false;
          }

        }else{
          _showMessage("error".tr(), "try_again_later".tr(), true);
        }

      }else{
        MainHelper.hideLoadingDialog(context);
        _showMessage("error".tr(), "try_again_later".tr(), true);
      }
    }

  }

  Future<void> _verifyCodeFromEmail(String pinCode) async {
    ParseResponse parseResponse;

    parseResponse = await CloudCodeHelper.verifyCodeSent(
      objectId: _user!.objectId!,
      code: pinCode,
    );

    if(parseResponse.success){
      MainHelper.hideLoadingDialog(context);

      if(parseResponse.result != null && parseResponse.result){
        _moveToPage(2);
      }else{
        _pinCodeController.text = "";
        _showMessage("error".tr(), "auth.invalid_code".tr(), true);
      }

    }else{
      MainHelper.hideLoadingDialog(context);
      _showMessage("error".tr(), "try_again_later".tr(), true);
    }
  }


  // ---------- Reset Password Methods --------------
  _checkPasswordLength(){
    if(_passwordEditingController.text.length < 8){
      MainHelper.showAppNotificationAdvanced(
        title: "auth.password_error".tr(),
        context: context,
        isError: true,
        message: "auth.password_length".tr(),
      );
      return;
    }

    _resetPassword();
  }

  Future<void> _resetPassword() async {
    MainHelper.showLoadingDialog(context);

    ParseResponse parseResponse;

    parseResponse = await CloudCodeHelper.resetUserPassword(
      user: _user!,
      password: _passwordEditingController.text.trim(),
    );

    if(parseResponse.success){
      MainHelper.hideLoadingDialog(context);

      MainHelper.showAppNotificationAdvanced(
          context: context,
          isError: false,
          title: "reset.password_updated_title".tr(),
          message: "reset.password_updated_message".tr());

      _emailEditingController.text = '';

      _moveToPage(0);
    }else{
      MainHelper.hideLoadingDialog(context);
      _showMessage("error".tr(), "try_again_later".tr(), true);
    }
  }

}
