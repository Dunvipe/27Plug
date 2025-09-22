// ignore_for_file: close_sinks, prefer_function_declarations_over_variables, use_build_context_synchronously

import 'dart:async';
import 'dart:ui';

import 'package:challenge/views/authentication/phone_auth_signup_page.dart';
import 'package:challenge/views/authentication/signup_page.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:challenge/models/UserModel.dart';
import 'package:challenge/utilities/helper_classes/main_helper.dart';
import 'package:challenge/widgets/custom_widgets/container_with_corner.dart';
import 'package:challenge/utilities/main_utilities/colors.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:challenge/utilities/main_utilities/challenge_exeption.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/analytics_service.dart';
import '../../utilities/main_utilities/shared_manager.dart';
import '../../utilities/main_utilities/size.dart';
import '../../widgets/components_widgets/app_main_button.dart';
import '../../widgets/components_widgets/custom_container.dart';
import '../../widgets/components_widgets/form_input_widget.dart';
import '../../widgets/components_widgets/primary_gradient_button_widget.dart';
import '../../widgets/custom_widgets/terms_and_policy.dart';
import '../../widgets/custom_widgets/text_with_tap.dart';
import '../global/global_loading_page.dart';
import 'forgot_password_page.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({Key? key}) : super(key: key);

  static const String route = '/welcome';

  @override
  // ignore: library_private_types_in_public_api
  _SignInPageState createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  get size => MediaQuery.of(context).size;

  final Future<SharedPreferences> prefs = SharedPreferences.getInstance();

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  StreamController<ErrorAnimationType>? errorController;
  bool hasError = false;

  int position = 0;

  bool hidePassword = true;

  bool isFormValid = false;

  _togglePasswordVisibility(){
    setState(() {
      hidePassword = !hidePassword;
    });
  }

  _checkFormValidation(){
    if(
      emailController.text.trim().isNotEmpty &&
      passwordController.text.trim().isNotEmpty
    ){
      setState(() {
        isFormValid = true;
      });
    } else {
      setState(() {
        isFormValid = false;
      });
    }
  }

  @override
  void initState() {
    errorController = StreamController<ErrorAnimationType>();
    super.initState();
  }

  @override
  void dispose() {
    errorController!.close();
    super.dispose();
  }

  Future<void> showSuccess() async {
    MainHelper.hideLoadingDialog(context);

    UserModel? currentUser = await ParseUser.currentUser();
    if (currentUser != null) {
      MainHelper.goToNavigatorScreen(
          context,
          GlobalLoadingPage(
            currentUser: currentUser,
          ),
          finish: true,
          back: false);
    }
  }

  void showError(int error) {
    MainHelper.hideLoadingDialog(context);

    if (error == ChallengeException.connectionFailed) {
      MainHelper.showAppNotificationAdvanced(
          context: context, title: "error".tr(), message: "not_connected".tr());
    } else if (error == ChallengeException.accountBlocked) {
      MainHelper.showAppNotificationAdvanced(
          context: context,
          title: "error".tr(),
          message: "auth.account_blocked".tr());
    } else if (error == ChallengeException.accountDeleted) {
      MainHelper.showAppNotificationAdvanced(
          context: context,
          title: "error".tr(),
          message: "auth.account_deleted".tr());
    } else {
      MainHelper.showAppNotificationAdvanced(
          context: context,
          title: "error".tr(),
          message: "auth.invalid_credentials".tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: _formPage(
          showLeading: true,
          title: "registration_".tr(),
          bodyContent: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FormInput(
                          hintText: "email_".tr(),
                          inputController: emailController,
                          inputType: TextInputType.emailAddress,
                          labelText: "email_".tr(),
                          controlLabel: false,
                          paddingRight: 35,
                          borderColor: kContentColorDarkTheme,
                          onChanged: (value) => _checkFormValidation()
                      ),
                      Stack(
                        children: [
                          FormInput(
                              hintText: 'auth.password_'.tr(),
                              inputController: passwordController,
                              inputType: TextInputType.text,
                              labelText: 'auth.password_'.tr(),
                              controlLabel: false,
                              obscureText: hidePassword,
                              paddingRight: 35,
                              borderColor: kContentColorDarkTheme,
                              onChanged: (value) => _checkFormValidation()
                          ),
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
                      ),
                      PrimaryGradientButton(
                        context: context,
                        buttonText: "continue_".tr(),
                        marginVertical: 20,
                        padding: const EdgeInsets.all(30),
                        backgroundColor: isFormValid
                            ? kPrimaryColor
                            : kColorsGrey200,
                        textColor: isFormValid
                            ? kColorsGrey200
                            : kPrimaryColor,
                        height: size.height * .055,
                        onPressed: () {
                          if (isFormValid) {
                            _login();
                          }
                        },
                      ),
                      TextWithTap(
                        "auth.forgot_password".tr(),
                        color: Colors.white,
                        // fontWeight: FontWeight.bold,
                        marginTop: size.width / 20,
                        fontSize: size.height * 0.015,
                        onTap: () => MainHelper.goToNavigatorScreen(
                            context, const ForgotPasswordPage()),
                      ),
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
                            const PhoneAuthSignUpPage(),
                          ),
                          marginLeft: 10,
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: screenSize.height * 0.06,),
              ],
            ),
          ),
        ),
    );
  }

  Widget _oldLoginPage(){
    return Scaffold(
      backgroundColor: kTransparentColor,
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: kTransparentColor,
        leading: const BackButton(color: kContentColorDarkTheme,),
      ),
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
            child: Stack(
              children: [
                ContainerCorner(
                  borderWidth: 0,
                  height: size.height,
                  width: size.width,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextWithTap(
                        "registration_".tr().toUpperCase(),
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
                              controller: emailController,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: size.height * 0.02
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
                        imageDecoration: "assets/images/btn_design.png",
                        radiusTopLeft: 20,
                        marginTop: size.width / 30,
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
                                  obscureText: hidePassword,
                                  keyboardType: TextInputType.visiblePassword,
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  controller: passwordController,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: size.height * 0.02,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: "password_".tr().toLowerCase(),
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
                      AppMainButton(
                        buttonText: "login_".tr(),
                        onPressed: () {
                          if (emailController.text.isEmpty ||
                              passwordController.text.isEmpty) {
                            MainHelper.showAppNotificationAdvanced(
                              title: "auth.empty_fields_title".tr(),
                              message: "auth.empty_fields_explain".tr(),
                              context: context,
                              isError: true,
                            );
                          } else {
                            _login();
                          }
                        },
                      ),
                      TextWithTap(
                        "auth.forgot_password".tr().toUpperCase(),
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        marginTop: size.width / 20,
                        fontSize: size.height * 0.017,
                        onTap: () => MainHelper.goToNavigatorScreen(
                            context, const ForgotPasswordPage()),
                      ),
                      TextWithTap(
                        "auth.dont_you_have".tr().toUpperCase(),
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        marginTop: size.height * 0.04,
                        fontSize: size.height * 0.017,
                        onTap: () => MainHelper.goToNavigatorScreen(
                            context, const SignUpPage()),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            runSpacing: 0,
                            spacing: 0,
                            children: [
                              TextWithTap(
                                "agree_with".tr(),
                                color: Colors.white,
                                fontSize: size.height * 0.015,
                              ),
                              TextWithTap(
                                "policy".tr(),
                                color: kPrimaryColor,
                                fontSize: size.height * 0.015,
                                onTap: () => MainHelper.goToWebPage(context,
                                    pageType: MainHelper.pageTypePrivacy),
                              ),
                              TextWithTap(
                                "and".tr(),
                                color: Colors.white,
                                fontSize: size.height * 0.015,
                              ),
                              TextWithTap(
                                  "terms".tr(),
                                  color: kPrimaryColor,
                                  fontSize: size.height * 0.015,
                                  onTap: () => MainHelper.goToWebPage(context,
                                      pageType: MainHelper.pageTypeTerms)
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
                  left: screenSize.width / 23, right: screenSize.width / 23),
              child: bodyContent,
            ),
          ],
        ),
      ),
    );
  }

  _login() async {
    MainHelper.showLoadingDialog(context);

    /*QueryBuilder<UserModel> queryBuilder =
        QueryBuilder<UserModel>(UserModel.forQuery());
    queryBuilder.whereEqualTo(UserModel.keyEmailPublic,
        emailController.text.trim());

    ParseResponse response0 = await queryBuilder.query();

    if (response0.success && response0.results != null) { }*/

    final user = ParseUser(emailController.text.trim(),
        passwordController.text.trim(), null);

    var response = await user.login();

    if (response.success) {
      MainHelper.hideLoadingDialog(context);
      UserModel? currentUser = await ParseUser.currentUser();

      // updates current installation's user
      prefs.then((SharedPreferences sharedPreferences) {
        MainHelper.initInstallation(currentUser,
            SharedManager.getDeviceToken(sharedPreferences));
      });

      Analytics analytics = Analytics();
      analytics.seTUserId(currentUser!);
      analytics.newLogginEvent('Email/password');

      MainHelper.goToNavigatorScreen(
          context,
          GlobalLoadingPage(
            currentUser: currentUser,
          ),
          back: false,
          finish: true);
    } else {
      MainHelper.hideLoadingDialog(context);

      MainHelper.showAppNotificationAdvanced(
          isError: true,
          context: context,
          title: "phone_login.login_error_title".tr(),
          message: "phone_login.login_error_explain".tr());
    }
  }

}
